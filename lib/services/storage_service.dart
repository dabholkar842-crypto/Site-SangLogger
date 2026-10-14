import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  static final StorageService instance = StorageService._internal();
  StorageService._internal();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload before-photograph to Firebase Storage:
  /// `snag_photos/{snagId}/before/{uniqueFileName}`
  Future<String> uploadBeforePhoto({
    required String snagId,
    required File imageFile,
  }) async {
    return _uploadPhoto(
      snagId: snagId,
      subfolder: 'before',
      imageFile: imageFile,
    );
  }

  /// Upload after-photograph to Firebase Storage:
  /// `snag_photos/{snagId}/after/{uniqueFileName}`
  Future<String> uploadAfterPhoto({
    required String snagId,
    required File imageFile,
  }) async {
    return _uploadPhoto(
      snagId: snagId,
      subfolder: 'after',
      imageFile: imageFile,
    );
  }

  Future<String> _uploadPhoto({
    required String snagId,
    required String subfolder,
    required File imageFile,
  }) async {
    if (!await imageFile.exists()) {
      throw 'The selected image file does not exist on disk.';
    }

    final fileSizeInBytes = await imageFile.length();
    // 15 MB limit
    if (fileSizeInBytes > 15 * 1024 * 1024) {
      throw 'Image file exceeds the 15 MB size limit.';
    }

    final extension = imageFile.path.split('.').last.toLowerCase();
    final allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];
    final ext = allowedExtensions.contains(extension) ? extension : 'jpg';

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = '${subfolder}_$timestamp.$ext';
    final storagePath = 'snag_photos/$snagId/$subfolder/$fileName';

    try {
      final storageRef = _storage.ref().child(storagePath);
      final metadata = SettableMetadata(
        contentType: 'image/$ext',
        customMetadata: {
          'snagId': snagId,
          'type': subfolder,
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      );

      final uploadTask = storageRef.putFile(imageFile, metadata);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } on FirebaseException catch (e) {
      throw 'Failed to upload photo to Firebase Storage: ${e.message ?? e.code}';
    } catch (e) {
      throw 'Photo upload error: $e';
    }
  }
}
