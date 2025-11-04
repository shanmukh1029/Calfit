import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:calfit/data/dao/food_photo_dao.dart';
import 'package:calfit/core/mongodb_config.dart';
import 'package:calfit/data/models/models.dart';

final photoManagementServiceProvider = Provider<PhotoManagementService>((ref) {
  return PhotoManagementService(ref);
});

class PhotoManagementService {
  final Ref _ref;
  static const int maxStorageSizeMB = 100; // 100MB limit
  static const int maxStorageSizeBytes = maxStorageSizeMB * 1024 * 1024;
  static const int compressionQuality = 70;

  PhotoManagementService(this._ref);

  Future<String> get _photosDirectory async {
    final appDir = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(appDir.path, 'food_photos'));
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }
    return photosDir.path;
  }

  Future<FoodPhoto> savePhoto({
    required String userId,
    required File imageFile,
    required PhotoType type,
    int? entryId,
  }) async {
    // Compress image before saving
    final compressedImage = await _compressImage(imageFile);
    
    // Generate unique filename
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = p.extension(imageFile.path);
    final fileName = '${userId}_${timestamp}_${type.name}$extension';
    
    // Save to photos directory
    final photosDir = await _photosDirectory;
    final filePath = p.join(photosDir, fileName);
    final savedFile = await File(filePath).writeAsBytes(compressedImage);
    
    // Create FoodPhoto record
    final photo = FoodPhoto(
      userId: userId,
      filePath: filePath,
      fileName: fileName,
      fileSizeBytes: compressedImage.length,
      capturedAt: DateTime.now(),
      entryId: entryId,
      type: type,
    );

    // Save to database
    final mongoClient = _ref.read(mongoDBProvider);
    final dao = FoodPhotoDao(mongoClient);
    final id = await dao.insert(photo);

    // Check storage limits and cleanup if needed
    await _checkStorageLimits(userId);

    return FoodPhoto(
      id: id,
      userId: photo.userId,
      filePath: photo.filePath,
      fileName: photo.fileName,
      fileSizeBytes: photo.fileSizeBytes,
      capturedAt: photo.capturedAt,
      entryId: photo.entryId,
      type: photo.type,
    );
  }

  Future<Uint8List> _compressImage(File imageFile) async {
    final result = await FlutterImageCompress.compressWithFile(
      imageFile.absolute.path,
      quality: compressionQuality,
      format: CompressFormat.jpeg,
    );
    
    return result ?? await imageFile.readAsBytes();
  }

  Future<File?> getPhotoFile(FoodPhoto photo) async {
    final file = File(photo.filePath);
    if (await file.exists()) {
      return file;
    }
    return null;
  }

  Future<List<FoodPhoto>> getUserPhotos(String userId) async {
    final mongoClient = _ref.read(mongoDBProvider);
    final dao = FoodPhotoDao(mongoClient);
    return await dao.getByUserId(userId);
  }

  Future<List<FoodPhoto>> getEntryPhotos(String entryId) async {
    final mongoClient = _ref.read(mongoDBProvider);
    final dao = FoodPhotoDao(mongoClient);
    return await dao.getByEntryId(entryId);
  }

  Future<void> deletePhoto(FoodPhoto photo) async {
    // Delete file from storage
    final file = File(photo.filePath);
    if (await file.exists()) {
      await file.delete();
    }

    // Delete from database
    if (photo.id != null) {
      final mongoClient = _ref.read(mongoDBProvider);
      final dao = FoodPhotoDao(mongoClient);
      await dao.delete(photo.id!);
    }
  }

  Future<void> deleteEntryPhotos(String entryId) async {
    final photos = await getEntryPhotos(entryId);
    for (final photo in photos) {
      await deletePhoto(photo);
    }
  }

  Future<void> _checkStorageLimits(String userId) async {
    final mongoClient = _ref.read(mongoDBProvider);
    final dao = FoodPhotoDao(mongoClient);
    
    final totalSize = await dao.getTotalStorageSize(userId);
    
    if (totalSize > maxStorageSizeBytes) {
      // Delete oldest photos until under limit
      final photosToDelete = await dao.getOldestPhotos(userId, 10);
      for (final photo in photosToDelete) {
        await deletePhoto(photo);
        
        // Check if we're now under the limit
        final newTotalSize = await dao.getTotalStorageSize(userId);
        if (newTotalSize <= maxStorageSizeBytes * 0.8) { // Leave 20% buffer
          break;
        }
      }
    }
  }

  Future<int> getStorageUsage(String userId) async {
    final mongoClient = _ref.read(mongoDBProvider);
    final dao = FoodPhotoDao(mongoClient);
    return await dao.getTotalStorageSize(userId);
  }

  Future<String> getStorageUsageFormatted(String userId) async {
    final bytes = await getStorageUsage(userId);
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  Future<void> cleanupOrphanedPhotos(String userId) async {
    final photos = await getUserPhotos(userId);
    for (final photo in photos) {
      final file = File(photo.filePath);
      if (!await file.exists()) {
        // Remove database record for missing file
        if (photo.id != null) {
          final mongoClient = _ref.read(mongoDBProvider);
          final dao = FoodPhotoDao(mongoClient);
          await dao.delete(photo.id!);
        }
      }
    }
  }
}