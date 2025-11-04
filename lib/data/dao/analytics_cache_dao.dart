import 'package:calfit/data/models/models.dart';
import 'package:calfit/core/mongodb_config.dart';

class AnalyticsCacheDao {
  final MongoDBClient mongoClient;
  AnalyticsCacheDao(this.mongoClient);

  Future<AnalyticsDayTotals?> getForDate(String date) async {
    // Use analytics/daily endpoint with date range
    final response = await mongoClient.get('/analytics/daily?start_date=$date&end_date=$date');
    if (response != null && response['analytics'] != null && (response['analytics'] as List).isNotEmpty) {
      final dayData = response['analytics'][0];
      return AnalyticsDayTotals(
        userId: dayData['userId'] ?? '',
        date: date,
        caloriesTotal: dayData['totalCalories']?.toDouble() ?? 0.0,
        proteinTotal: dayData['totalProtein']?.toDouble() ?? 0.0,
        carbsTotal: dayData['totalCarbs']?.toDouble() ?? 0.0,
        fatTotal: dayData['totalFat']?.toDouble() ?? 0.0,
      );
    }
    return null;
  }

  Future<AnalyticsDayTotals?> getForDateAndUser(String date, String userId) async {
    // Same as getForDate since backend filters by authenticated user
    return await getForDate(date);
  }

  Future<bool> upsert(AnalyticsDayTotals totals) async {
    // Analytics are computed on-demand from entries, no need to cache
    return true;
  }
}
