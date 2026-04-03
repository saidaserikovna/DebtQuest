import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'Firebase has not been configured for macOS in this project.',
        );
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        throw UnsupportedError(
          'Firebase is only configured for Android and iOS in this project.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDrFMJcyaRJxvo3WI7I8LWvCzALGcB8U7Q',
    appId: '1:1087413216668:android:0bef4bdcbf6b914fb45459',
    messagingSenderId: '1087413216668',
    projectId: 'debtquest-61e20',
    storageBucket: 'debtquest-61e20.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCvwE9jAlI523-ezINDwCGoIQgC6eaUOeU',
    appId: '1:1087413216668:ios:127d1a1bc55f7789b45459',
    messagingSenderId: '1087413216668',
    projectId: 'debtquest-61e20',
    storageBucket: 'debtquest-61e20.firebasestorage.app',
    iosClientId:
        '1087413216668-q2pgb7gk8u4mf0r09m6g3asmje38tdri.apps.googleusercontent.com',
    iosBundleId: 'com.debtquest.game',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDrFMJcyaRJxvo3WI7I8LWvCzALGcB8U7Q',
    appId: '1:1087413216668:android:0bef4bdcbf6b914fb45459',
    messagingSenderId: '1087413216668',
    projectId: 'debtquest-61e20',
    authDomain: 'debtquest-61e20.firebaseapp.com',
    storageBucket: 'debtquest-61e20.firebasestorage.app',
  );
}
