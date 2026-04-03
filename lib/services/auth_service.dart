import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import 'firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestore = FirestoreService();
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static bool _googleInitialized = false;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signUp(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    try {
      await _ensureUserProfile(
        credential.user,
        fallbackEmail: email,
      );
      return credential;
    } catch (_) {
      try {
        await credential.user?.delete();
      } catch (_) {
        // Keep the original Firestore/setup error.
      }
      rethrow;
    }
  }

  Future<UserCredential> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _ensureUserProfile(
      credential.user,
      fallbackEmail: email,
    );
    return credential;
  }

  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider()
        ..setCustomParameters({'prompt': 'select_account'});
      final credential = await _auth.signInWithPopup(provider);
      await _ensureUserProfile(
        credential.user,
        fallbackEmail: credential.user?.email ?? '',
        displayName: credential.user?.displayName,
        photoUrl: credential.user?.photoURL,
      );
      return credential;
    }

    await _ensureGoogleInitialized();
    final account = await _googleSignIn.authenticate();
    final auth = account.authentication;
    final credential = await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: auth.idToken),
    );
    await _ensureUserProfile(
      credential.user,
      fallbackEmail: account.email,
      displayName: account.displayName,
      photoUrl: account.photoUrl,
    );
    return credential;
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Ignore if Google Sign-In was not active on this platform.
    }
    await _auth.signOut();
  }

  Future<void> _ensureUserProfile(
    User? firebaseUser, {
    required String fallbackEmail,
    String? displayName,
    String? photoUrl,
  }) async {
    final user = firebaseUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'null-user',
        message: 'Firebase user was not returned after authentication.',
      );
    }

    final existing = await _firestore.getUser(user.uid);
    if (existing != null) {
      final needsUpdate = (displayName != null &&
              displayName.isNotEmpty &&
              existing.name == 'Player') ||
          (photoUrl != null &&
              photoUrl.isNotEmpty &&
              existing.profileImageUrl != photoUrl);
      if (needsUpdate) {
        await _firestore.updateUserFields(user.uid, {
          if (displayName != null && displayName.isNotEmpty) 'name': displayName,
          if (photoUrl != null && photoUrl.isNotEmpty) 'profileImageUrl': photoUrl,
        });
      }
      return;
    }

    await _firestore.createUser(
      UserModel(
        uid: user.uid,
        email: user.email ?? fallbackEmail,
        name: displayName?.trim().isNotEmpty == true
            ? displayName!.trim()
            : 'Player',
        profileImageUrl:
            photoUrl?.trim().isNotEmpty == true ? photoUrl!.trim() : null,
      ),
    );
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await _googleSignIn.initialize();
    _googleInitialized = true;
  }
}
