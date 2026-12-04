// PURPOSE:  Handles photos.
// USES:     image_picker, Firebase Storage, image.
// STRATEGY: Try Firebase Storage first. If it fails, save a small compressed copy as text in Firestore.
// DOES:     Pick from camera or gallery, compress, upload and delete photos.

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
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

  // Open camera or gallery and shrink large photos.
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

  /// Uploads a photo and returns the reference to save with the meal/profile:
  ///  1. Firebase Storage download URL (normal path).
  ///  2. If Storage is unavailable (not enabled on the project, or offline),
  ///     a compressed JPEG as a `data:` URL. It is small enough (about
  ///     30-60 KB) to live inside the Firestore document, so the photo still
  ///     syncs to the cloud and other devices.
  ///  3. The local file path, only if the image could not be encoded.
  /// [maxSide] is the longest edge of the fallback copy (480 for meals,
  /// 256 for avatars).
  Future<String?> uploadMealImage({
    required String userId,
    required String mealId,
    required XFile file,
    int maxSide = 480,
  }) async {
    _isUploading = true;
    notifyListeners();

    try {
      if (_isStorageAvailable && _firebaseStorage != null && !kIsWeb) {
        try {
          final ref = _firebaseStorage!
              .ref()
              .child('users')
              .child(userId)
              .child('meals')
              .child('${mealId}_${DateTime.now().millisecondsSinceEpoch}.jpg');
          final uploadTask = await ref
              .putFile(File(file.path), SettableMetadata(contentType: 'image/jpeg'))
              .timeout(const Duration(seconds: 15));
          return await uploadTask.ref.getDownloadURL();
        } catch (e) {
          debugPrint('Firebase Storage upload failed ($e). Saving a compressed copy in Firestore instead.');
        }
      }
      return await encodeDataUrl(file, maxSide: maxSide) ?? file.path;
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  /// Compresses an image to a small JPEG `data:` URL (runs off the UI thread).
  Future<String?> encodeDataUrl(XFile file, {int maxSide = 480}) async {
    try {
      final bytes = await file.readAsBytes();
      final jpg = await compute(_compressJpeg, _CompressJob(bytes, maxSide));
      if (jpg == null) return null;
      return 'data:image/jpeg;base64,${base64Encode(jpg)}';
    } catch (e) {
      debugPrint('Could not compress image: $e');
      return null;
    }
  }

  // Delete the photo from Firebase Storage if it is stored there.
  Future<void> deleteImage(String? imageUrl) async {
    if (imageUrl == null || imageUrl.isEmpty) return;
    try {
      // Only images we uploaded to Firebase Storage are deleted. Demo images
      // (Unsplash URLs) and local gallery files are left untouched.
      if (_isStorageAvailable &&
          _firebaseStorage != null &&
          (imageUrl.contains('firebasestorage.googleapis.com') || imageUrl.startsWith('gs://'))) {
        final ref = _firebaseStorage!.refFromURL(imageUrl);
        await ref.delete();
      }
    } on FirebaseException catch (e) {
      // object-not-found means it is already gone, which is fine
      if (e.code != 'object-not-found') debugPrint('Error deleting image [${e.code}]: ${e.message}');
    } catch (e) {
      debugPrint('Error deleting image: $e');
    }
  }
}

/// Arguments for [_compressJpeg] (passed to a background isolate).
class _CompressJob {
  final Uint8List bytes;
  final int maxSide;
  const _CompressJob(this.bytes, this.maxSide);
}

/// Decodes, shrinks so the longest edge is at most [maxSide], and re-encodes
/// as JPEG quality 70. Top-level so it can run in `compute`.
Uint8List? _compressJpeg(_CompressJob job) {
  final decoded = img.decodeImage(job.bytes);
  if (decoded == null) return null;
  final oriented = img.bakeOrientation(decoded);
  final resized = oriented.width >= oriented.height
      ? img.copyResize(oriented, width: oriented.width > job.maxSide ? job.maxSide : oriented.width)
      : img.copyResize(oriented, height: oriented.height > job.maxSide ? job.maxSide : oriented.height);
  return Uint8List.fromList(img.encodeJpg(resized, quality: 70));
}
