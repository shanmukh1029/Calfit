import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calfit/data/dao/daily_entry_dao.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/data/repo/analytics_repo.dart';
import 'package:calfit/services/auth_service.dart';
import 'package:calfit/core/mongodb_config.dart';

final logRepositoryProvider = Provider<LogRepository>((ref) {
  return LogRepository(ref);
});

class LogRepository {
  final Ref _ref;
  const LogRepository(this._ref);

  Future<List<DailyEntry>> entriesForDate(String date, {String? userId}) async {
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
    
    if (currentUserId == null) return [];
    
    return DailyEntryDao(mongoClient).getForDateAndUser(date, currentUserId);
  }

  Future<String?> addEntry(DailyEntry entry) async {
    final mongoClient = _ref.read(mongoDBProvider);
    final id = await DailyEntryDao(mongoClient).insert(entry);
    await _ref.read(analyticsRepositoryProvider).recomputeForDate(entry.date, userId: entry.userId);
    return id;
  }

  Future<bool> updateEntry(DailyEntry entry) async {
    final mongoClient = _ref.read(mongoDBProvider);
    final updated = await DailyEntryDao(mongoClient).update(entry);
    await _ref.read(analyticsRepositoryProvider).recomputeForDate(entry.date, userId: entry.userId);
    return updated;
  }

  Future<bool> deleteEntry(String id, String date, String userId) async {
    final mongoClient = _ref.read(mongoDBProvider);
    final deleted = await DailyEntryDao(mongoClient).delete(id);
    await _ref.read(analyticsRepositoryProvider).recomputeForDate(date, userId: userId);
    return deleted;
  }
}
