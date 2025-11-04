import 'package:calfit/data/models/models.dart';
import 'package:calfit/core/mongodb_config.dart';

class FoodPhotoDao {
  final MongoDBClient mongoClient;
  FoodPhotoDao(this.mongoClient);

  Future<String?> insert(FoodPhoto photo) async {
    final response = await mongoClient.post('/photos', photo.toMap());
    if (response != null && response['photo'] != null) {
      return response['photo']['_id'];
    }
    return null;
  }

  Future<FoodPhoto?> getById(String id) async {
    final response = await mongoClient.get('/photos/$id');
    if (response != null && response['photo'] != null) {
      return FoodPhoto.fromMap(response['photo']);
    }
    return null;
  }

  Future<List<FoodPhoto>> getByUserId(String userId) async {
    final response = await mongoClient.get('/photos/user/$userId');
    if (response != null && response['photos'] != null) {
      return (response['photos'] as List)
          .map((photo) => FoodPhoto.fromMap(photo))
          .toList();
    }
    return [];
  }

  Future<List<FoodPhoto>> getByEntryId(String entryId) async {
    final response = await mongoClient.get('/photos/entry/$entryId');
    if (response != null && response['photos'] != null) {
      return (response['photos'] as List)
          .map((photo) => FoodPhoto.fromMap(photo))
          .toList();
    }
    return [];
  }

  Future<List<FoodPhoto>> getByType(String userId, PhotoType type) async {
    final response = await mongoClient.get('/photos/user/$userId?type=${type.name}');
    if (response != null && response['photos'] != null) {
      return (response['photos'] as List)
          .map((photo) => FoodPhoto.fromMap(photo))
          .toList();
    }
    return [];
  }

  Future<bool> update(FoodPhoto photo) async {
    if (photo.id == null) return false;
    final response = await mongoClient.put('/photos/${photo.id}', photo.toMap());
    return response != null;
  }

  Future<bool> delete(String id) async {
    return await mongoClient.delete('/photos/$id');
  }

  Future<bool> deleteByEntryId(String entryId) async {
    return await mongoClient.delete('/photos/entry/$entryId');
  }

  Future<bool> deleteByUserId(String userId) async {
    return await mongoClient.delete('/photos/user/$userId');
  }

  Future<int> getTotalStorageSize(String userId) async {
    final response = await mongoClient.get('/photos/storage-size?userId=$userId');
    if (response != null && response['totalSize'] != null) {
      return response['totalSize'];
    }
    return 0;
  }

  Future<List<FoodPhoto>> getOldestPhotos(String userId, int limit) async {
    final response = await mongoClient.get('/photos/oldest?userId=$userId&limit=$limit');
    if (response != null && response['photos'] != null) {
      return (response['photos'] as List)
          .map((photo) => FoodPhoto.fromMap(photo))
          .toList();
    }
    return [];
  }
}