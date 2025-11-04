import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calfit/data/models/streak_record.dart';
import 'package:calfit/data/models/achievement.dart';
import 'package:calfit/data/dao/streak_record_dao.dart';
import 'package:calfit/core/mongodb_config.dart';
import 'package:calfit/services/auth_service.dart';

class StreakTrackingService {
  static const double goalToleranceCalories = 50.0;
  static const int maxStreakFreezesPerWeek = 1;

  final StreakRecordDao _streakDao;

  StreakTrackingService(this._streakDao);

  /// Check if daily goal is achieved within tolerance
  bool checkGoalAchievement({
    required double caloriesConsumed,
    required double calorieTarget,
    double? customTolerance,
  }) {
    final tolerance = customTolerance ?? goalToleranceCalories;
    final variance = (caloriesConsumed - calorieTarget).abs();
    return variance <= tolerance;
  }

  /// Update daily streak record
  Future<void> updateDailyStreak({
    required String userId,
    required DateTime date,
    required double caloriesConsumed,
    required double calorieTarget,
  }) async {
    final variance = caloriesConsumed - calorieTarget;
    final goalAchieved = checkGoalAchievement(
      caloriesConsumed: caloriesConsumed,
      calorieTarget: calorieTarget,
    );

    final record = StreakRecord(
      userId: userId,
      date: date,
      goalAchieved: goalAchieved,
      caloriesConsumed: caloriesConsumed,
      calorieTarget: calorieTarget,
      variance: variance,
      status: goalAchieved ? StreakStatus.achieved : StreakStatus.missed,
      createdAt: DateTime.now(),
    );

    await _streakDao.insertStreakRecord(record);
  }

  /// Get current streak summary for user
  Future<StreakSummary> getCurrentStreak(String userId) async {
    final currentStreak = await _streakDao.getCurrentStreak(userId);
    final longestStreak = await _streakDao.getLongestStreak(userId);
    final totalAchievementDays = await _streakDao.getTotalAchievementDays(userId);
    final lastAchievementDate = await _streakDao.getLastAchievementDate(userId);
    final streakFreezesUsed = await _streakDao.getStreakFreezesUsedThisWeek(userId);
    
    // Calculate available streak freezes
    final streakFreezesAvailable = maxStreakFreezesPerWeek - streakFreezesUsed;
    
    // Check milestones reached
    final milestonesReached = _getMilestonesReached(currentStreak);

    return StreakSummary(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      totalAchievementDays: totalAchievementDays,
      lastAchievementDate: lastAchievementDate,
      streakFreezesAvailable: streakFreezesAvailable,
      streakFreezesUsed: streakFreezesUsed,
      milestonesReached: milestonesReached,
    );
  }

  /// Check if user can use streak freeze
  Future<bool> canUseStreakFreeze(String userId, DateTime date) async {
    final freezesUsed = await _streakDao.getStreakFreezesUsedThisWeek(userId);
    return freezesUsed < maxStreakFreezesPerWeek;
  }

  /// Use streak freeze for a specific date
  Future<bool> useStreakFreeze(String userId, DateTime date) async {
    if (!await canUseStreakFreeze(userId, date)) {
      return false;
    }

    // Get existing record for the date
    final existingRecord = await _streakDao.getStreakRecordForDate(userId, date);
    
    if (existingRecord != null && !existingRecord.goalAchieved) {
      // Update the record to use streak freeze
      final updatedRecord = existingRecord.copyWith(
        streakFreezeUsed: true,
        status: StreakStatus.frozen,
      );
      
      await _streakDao.updateStreakRecord(updatedRecord);
      return true;
    }

    return false;
  }

  /// Get milestones reached for current streak
  List<StreakMilestone> _getMilestonesReached(int currentStreak) {
    return StreakMilestone.values
        .where((milestone) => currentStreak >= milestone.days)
        .toList();
  }

  /// Check for new milestones achieved
  Future<List<StreakMilestone>> checkNewMilestones(
    String userId,
    int previousStreak,
    int currentStreak,
  ) async {
    final previousMilestones = _getMilestonesReached(previousStreak);
    final currentMilestones = _getMilestonesReached(currentStreak);
    
    // Find newly achieved milestones
    return currentMilestones
        .where((milestone) => !previousMilestones.contains(milestone))
        .toList();
  }

  /// Get streak statistics for a date range
  Future<Map<String, dynamic>> getStreakStats(
    String userId, {
    int days = 30,
  }) async {
    final endDate = DateTime.now();
    final startDate = endDate.subtract(Duration(days: days));
    
    final records = await _streakDao.getStreakRecordsInRange(
      userId,
      startDate,
      endDate,
    );

    int achievedDays = 0;
    int totalDays = records.length;
    int streakFreezesUsed = 0;

    for (final record in records) {
      if (record.goalAchieved) achievedDays++;
      if (record.streakFreezeUsed) streakFreezesUsed++;
    }

    final achievementRate = totalDays > 0 ? achievedDays / totalDays : 0.0;

    return {
      'achievedDays': achievedDays,
      'totalDays': totalDays,
      'achievementRate': achievementRate,
      'streakFreezesUsed': streakFreezesUsed,
    };
  }

  /// Get weekly achievement pattern
  Future<List<bool>> getWeeklyPattern(String userId) async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    
    final weeklyPattern = <bool>[];
    
    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      final record = await _streakDao.getStreakRecordForDate(userId, date);
      weeklyPattern.add(record?.goalAchieved ?? false);
    }
    
    return weeklyPattern;
  }

  /// Check if user has perfect week (7 days achieved)
  Future<bool> hasPerfectWeek(String userId) async {
    final pattern = await getWeeklyPattern(userId);
    return pattern.every((achieved) => achieved);
  }

  /// Get streak recovery recommendation
  Future<String?> getStreakRecoveryRecommendation(String userId) async {
    final summary = await getCurrentStreak(userId);
    
    if (summary.currentStreak == 0 && summary.longestStreak > 0) {
      return "Don't worry! Your longest streak was ${summary.longestStreak} days. You can build an even better one starting today!";
    }
    
    if (summary.currentStreak > 0 && summary.currentStreak < 7) {
      return "Great start! You're ${7 - summary.currentStreak} days away from your first week milestone.";
    }
    
    return null;
  }

  /// Reset streak (for vacation/illness recovery)
  Future<void> resetStreak(String userId, {String? reason}) async {
    // This would mark a clean slate for streak tracking
    // Implementation would depend on business requirements
    // For now, we don't actually delete records, just note the reset
  }

  /// Get achievement rate trend
  Future<List<double>> getAchievementTrend(String userId, {int weeks = 4}) async {
    final trends = <double>[];
    final now = DateTime.now();
    
    for (int i = weeks - 1; i >= 0; i--) {
      final weekStart = now.subtract(Duration(days: (i + 1) * 7));
      final weekEnd = weekStart.add(const Duration(days: 6));
      
      final records = await _streakDao.getStreakRecordsInRange(
        userId,
        weekStart,
        weekEnd,
      );
      
      if (records.isNotEmpty) {
        final achieved = records.where((r) => r.goalAchieved).length;
        trends.add(achieved / records.length);
      } else {
        trends.add(0.0);
      }
    }
    
    return trends;
  }
}

// Provider for streak tracking service
final streakTrackingServiceProvider = Provider<StreakTrackingService>((ref) {
  final mongoClient = ref.watch(mongoDBProvider);
  return StreakTrackingService(StreakRecordDao(mongoClient));
});

// Provider for current user streak summary
final streakSummaryProvider = FutureProvider<StreakSummary?>((ref) async {
  try {
    final authService = ref.read(authServiceProvider);
    final userId = await authService.getCurrentUserId();
    if (userId == null) return null;

    final service = ref.watch(streakTrackingServiceProvider);
    return await service.getCurrentStreak(userId);
  } catch (e) {
    return null;
  }
});

// Provider for streak stats
final streakStatsProvider = FutureProvider.family<Map<String, dynamic>?, int>((ref, days) async {
  try {
    final authService = ref.read(authServiceProvider);
    final userId = await authService.getCurrentUserId();
    if (userId == null) return null;

    final service = ref.watch(streakTrackingServiceProvider);
    return await service.getStreakStats(userId, days: days);
  } catch (e) {
    return null;
  }
});