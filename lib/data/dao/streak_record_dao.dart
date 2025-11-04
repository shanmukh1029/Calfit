import 'package:calfit/data/models/streak_record.dart';
import 'package:calfit/core/mongodb_config.dart';

class StreakRecordDao {
  final MongoDBClient mongoClient;

  StreakRecordDao(this.mongoClient);

  Future<String?> insertStreakRecord(StreakRecord record) async {
    final response = await mongoClient.post('/streaks', record.toMap());
    if (response != null && response['streakRecord'] != null) {
      return response['streakRecord']['_id'];
    }
    return null;
  }

  Future<StreakRecord?> getStreakRecordForDate(String userId, DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final response = await mongoClient.get('/streaks?start_date=$dateStr&end_date=$dateStr');
    if (response != null && response['streakRecords'] != null && (response['streakRecords'] as List).isNotEmpty) {
      return StreakRecord.fromMap(response['streakRecords'][0]);
    }
    return null;
  }

  Future<List<StreakRecord>> getStreakRecordsInRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final startDateStr = startDate.toIso8601String().split('T')[0];
    final endDateStr = endDate.toIso8601String().split('T')[0];
    
    final response = await mongoClient.get('/streaks?start_date=$startDateStr&end_date=$endDateStr');
    if (response != null && response['streakRecords'] != null) {
      return (response['streakRecords'] as List)
          .map((streak) => StreakRecord.fromMap(streak))
          .toList();
    }
    return [];
  }

  Future<int> getCurrentStreak(String userId) async {
    final response = await mongoClient.get('/streaks/stats');
    if (response != null && response['currentStreak'] != null) {
      return response['currentStreak'];
    }
    return 0;
  }

  Future<int> getLongestStreak(String userId) async {
    final response = await mongoClient.get('/streaks/stats');
    if (response != null && response['longestStreak'] != null) {
      return response['longestStreak'];
    }
    return 0;
  }

  Future<int> getTotalAchievementDays(String userId) async {
    final response = await mongoClient.get('/streaks/stats');
    if (response != null && response['totalAchievedDays'] != null) {
      return response['totalAchievedDays'];
    }
    return 0;
  }

  Future<DateTime?> getLastAchievementDate(String userId) async {
    final response = await mongoClient.get('/streaks/stats');
    if (response != null && response['lastAchievementDate'] != null) {
      return DateTime.parse(response['lastAchievementDate']);
    }
    return null;
  }

  Future<int> getStreakFreezesUsedThisWeek(String userId) async {
    final response = await mongoClient.get('/streaks/stats');
    if (response != null && response['freezesUsedThisWeek'] != null) {
      return response['freezesUsedThisWeek'];
    }
    return 0;
  }

  Future<bool> updateStreakRecord(StreakRecord record) async {
    if (record.id == null) return false;
    final response = await mongoClient.put('/streaks/${record.id}', record.toMap());
    return response != null;
  }

  Future<bool> deleteStreakRecord(String recordId) async {
    return await mongoClient.delete('/streaks/$recordId');
  }

  Future<bool> deleteStreakRecordsForUser(String userId) async {
    return await mongoClient.delete('/streaks/user/$userId');
  }

  Future<List<StreakRecord>> getAllStreakRecordsForUser(String userId) async {
    final response = await mongoClient.get('/streaks/user/$userId');
    if (response != null && response['streaks'] != null) {
      return (response['streaks'] as List)
          .map((streak) => StreakRecord.fromMap(streak))
          .toList();
    }
    return [];
  }

  Future<Map<String, int>> getWeeklyAchievementStats(String userId) async {
    final response = await mongoClient.get('/streaks/weekly-stats?userId=$userId');
    if (response != null) {
      return {
        'achieved': response['achieved'] ?? 0,
        'total': response['total'] ?? 0,
      };
    }
    return {'achieved': 0, 'total': 0};
  }
}