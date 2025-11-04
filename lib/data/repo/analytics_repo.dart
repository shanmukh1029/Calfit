import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calfit/data/dao/analytics_cache_dao.dart';
import 'package:calfit/data/dao/daily_entry_dao.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/services/auth_service.dart';
import 'package:calfit/core/mongodb_config.dart';

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepository(ref);
});

class AnalyticsRepository {
  final Ref _ref;
  AnalyticsRepository(this._ref);

  Future<void> recomputeForDate(String date, {String? userId}) async {
    final mongoClient = _ref.read(mongoDBProvider);
    
    // Get userId if not provided
    String? currentUserId = userId;
    if (currentUserId == null) {
      try {
        final authService = _ref.read(authServiceProvider);
        currentUserId = await authService.getCurrentUserId();
      } catch (e) {
        currentUserId = 'demo_user'; // fallback
      }
    }
    
    if (currentUserId == null) return; // Can't proceed without user ID
    
    final entries = await DailyEntryDao(mongoClient).getForDateAndUser(date, currentUserId);

    double calories = 0;
    double protein = 0;
    double carbs = 0;
    double fat = 0;

    for (final e in entries) {
      calories += e.caloriesTotal;
      protein += e.proteinG ?? 0;
      carbs += e.carbsG ?? 0;
      fat += e.fatG ?? 0;
    }

    final totals = AnalyticsDayTotals(
      userId: currentUserId,
      date: date,
      caloriesTotal: calories,
      proteinTotal: protein,
      carbsTotal: carbs,
      fatTotal: fat,
    );

    await AnalyticsCacheDao(mongoClient).upsert(totals);
  }

  Future<AnalyticsDayTotals?> getCached(String date, {String? userId}) async {
    final mongoClient = _ref.read(mongoDBProvider);
    
    // Get userId if not provided
    String? currentUserId = userId;
    if (currentUserId == null) {
      try {
        final authService = _ref.read(authServiceProvider);
        currentUserId = await authService.getCurrentUserId();
      } catch (e) {
        currentUserId = 'demo_user'; // fallback
      }
    }
    
    if (currentUserId == null) return null;
    
    return AnalyticsCacheDao(mongoClient).getForDateAndUser(date, currentUserId);
  }
}
