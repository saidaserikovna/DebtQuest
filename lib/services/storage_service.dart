import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadHeroPortrait({
    required String uid,
    required XFile file,
  }) async {
    final extension = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : 'jpg';
    final ref = _storage.ref(
      'users/$uid/portraits/hero_${DateTime.now().millisecondsSinceEpoch}.$extension',
    );
    await ref.putData(await file.readAsBytes());
    return ref.getDownloadURL();
  }
}

