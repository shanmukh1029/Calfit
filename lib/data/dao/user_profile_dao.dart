import 'package:sqflite/sqflite.dart';
import 'package:calfit/data/models/models.dart';

class UserProfileDao {
  final Database db;
  UserProfileDao(this.db);

  Future<UserProfile?> getProfile() async {
    final rows = await db.query('user_profile', limit: 1);
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<UserProfile?> getProfileByUserId(String userId) async {
    final rows = await db.query(
      'user_profile',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<void> upsert(UserProfile profile) async {
    // Check if profile exists for this user
    final existing = await getProfileByUserId(profile.userId);
    
    if (existing != null) {
      // Update existing profile - exclude ID from update
      final updateMap = Map<String, Object?>.from(profile.toMap());
      updateMap.remove('id'); // Don't update the ID
      await db.update(
        'user_profile',
        updateMap,
        where: 'user_id = ?',
        whereArgs: [profile.userId],
      );
    } else {
      // Insert new profile - exclude ID to let auto-increment work
      final insertMap = Map<String, Object?>.from(profile.toMap());
      insertMap.remove('id'); // Let SQLite auto-increment the ID
      await db.insert(
        'user_profile',
        insertMap,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }
}
