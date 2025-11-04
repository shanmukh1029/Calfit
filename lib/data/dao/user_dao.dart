import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/core/mongodb_config.dart';

final userDaoProvider = Provider<UserDao>((ref) {
  final mongoClient = ref.watch(mongoDBProvider);
  return UserDao(mongoClient);
});

class UserDao {
  final MongoDBClient mongoClient;
  UserDao(this.mongoClient);

  Future<User?> getUserByUsername(String username) async {
    final response = await mongoClient.get('/users?username=$username');
    if (response != null && response['user'] != null) {
      return User.fromMap(response['user']);
    }
    return null;
  }

  Future<User?> getUserById(String id) async {
    final response = await mongoClient.get('/users/$id');
    if (response != null && response['user'] != null) {
      return User.fromMap(response['user']);
    }
    return null;
  }

  Future<String?> insertUser(User user) async {
    final response = await mongoClient.post('/users', user.toMap());
    if (response != null && response['user'] != null) {
      return response['user']['_id'];
    }
    return null;
  }

  Future<bool> updateUser(User user) async {
    final response = await mongoClient.put('/users/${user.id}', user.toMap());
    return response != null;
  }

  Future<bool> usernameExists(String username) async {
    final response = await mongoClient.get('/users/check-username?username=$username');
    if (response != null) {
      return response['exists'] == true;
    }
    return false;
  }
}
