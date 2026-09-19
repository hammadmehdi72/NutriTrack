import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService extends ChangeNotifier {
  final ImagePicker _picker = ImagePicker();
  FirebaseStorage? _firebaseStorage;
  bool _isStorageAvailable = false;
  bool _isUploading = false;

  bool get isUploading => _isUploading;
  bool get isStorageAvailable => _isStorageAvailable;

  Future<void> initialize() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        _firebaseStorage = FirebaseStorage.instance;
        _isStorageAvailable = true;
      }
    } catch (e) {
      debugPrint('Firebase Storage unavailable: $e. Storing media locally.');
      _isStorageAvailable = false;
    }
  }

  Future<XFile?> pickImage({required ImageSource source}) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      return pickedFile;
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  Future<String?> uploadMealImage({
    required String userId,
    required String mealId,
    required XFile file,
  }) async {
    _isUploading = true;
    notifyListeners();

    try {
      if (_isStorageAvailable && _firebaseStorage != null && !kIsWeb) {
        final ref = _firebaseStorage!
            .ref()
            .child('users')
            .child(userId)
            .child('meals')
            .child('${mealId}_${DateTime.now().millisecondsSinceEpoch}.jpg');

        final uploadTask = await ref.putFile(File(file.path));
        final downloadUrl = await uploadTask.ref.getDownloadURL();
        return downloadUrl;
      } else {
        // Local path fallback
        return file.path;
      }
    } catch (e) {
      debugPrint('Storage upload error: $e. Using local path.');
      return file.path;
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  Future<void> deleteImage(String? imageUrl) async {
    if (imageUrl == null || imageUrl.isEmpty) return;
    try {
      if (_isStorageAvailable && _firebaseStorage != null && imageUrl.startsWith('http')) {
        final ref = _firebaseStorage!.refFromURL(imageUrl);
        await ref.delete();
      } else if (!kIsWeb && File(imageUrl).existsSync()) {
        await File(imageUrl).delete();
      }
    } catch (e) {
      debugPrint('Error deleting image: $e');
    }
  }
}
