import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;
import '../core/utils/app_logger.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads a menu item image and returns the downloadable URL.
  Future<String> uploadMenuImage(File imageFile) async {
    try {
      // 1. Create a unique filename using timestamp and original extension
      String fileName = '${DateTime.now().millisecondsSinceEpoch}${path.extension(imageFile.path)}';
      
      // 2. Reference to the location in Storage
      Reference ref = _storage.ref().child('menu_images/$fileName');

      // 3. Start upload task
      UploadTask uploadTask = ref.putFile(imageFile);

      // 4. Wait for completion and get download URL
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } on FirebaseException catch (e) {
      throw Exception('Storage Error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Optional: Deletes an image from storage (for cleanup after menu item deletion).
  Future<void> deleteImage(String imageUrl) async {
    try {
      Reference ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      // We might ignore deletion failures for non-critical cleanup
      AppLogger.warning('Failed to delete image from storage: $e');
    }
  }
}
