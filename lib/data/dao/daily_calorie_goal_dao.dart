import 'package:calfit/data/models/daily_calorie_goal.dart';
import 'package:calfit/core/mongodb_config.dart';

class DailyCalorieGoalDao {
  final MongoDBClient mongoClient;

  DailyCalorieGoalDao(this.mongoClient);

  Future<String?> insertGoal(DailyCalorieGoal goal) async {
    final response = await mongoClient.post('/goals/calories', goal.toMap());
    if (response != null && response['goal'] != null) {
      return response['goal']['_id'];
    }
    return null;
  }

  Future<DailyCalorieGoal?> getGoalForDate(String userId, DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final response = await mongoClient.get('/goals/calories?date=$dateStr');
    if (response != null && response['goals'] != null && (response['goals'] as List).isNotEmpty) {
      return DailyCalorieGoal.fromMap(response['goals'][0]);
    }
    return null;
  }

  Future<DailyCalorieGoal?> getCurrentGoal(String userId) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final response = await mongoClient.get('/goals/calories?date=$today');
    if (response != null && response['goals'] != null && (response['goals'] as List).isNotEmpty) {
      return DailyCalorieGoal.fromMap(response['goals'][0]);
    }
    return null;
  }

  Future<List<DailyCalorieGoal>> getGoalsInRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final startDateStr = startDate.toIso8601String().split('T')[0];
    final endDateStr = endDate.toIso8601String().split('T')[0];
    
    final response = await mongoClient.get('/goals/calories?start_date=$startDateStr&end_date=$endDateStr');
    if (response != null && response['goals'] != null) {
      return (response['goals'] as List)
          .map((goal) => DailyCalorieGoal.fromMap(goal))
          .toList();
    }
    return [];
  }

  Future<DailyCalorieGoal?> getLatestGoal(String userId) async {
    // Use the same endpoint as getCurrentGoal since backend doesn't have /latest
    final today = DateTime.now().toIso8601String().split('T')[0];
    final response = await mongoClient.get('/goals/calories?date=$today');
    if (response != null && response['goals'] != null && (response['goals'] as List).isNotEmpty) {
      return DailyCalorieGoal.fromMap(response['goals'][0]);
    }
    return null;
  }

  Future<bool> updateGoal(DailyCalorieGoal goal) async {
    if (goal.id == null) return false;
    final response = await mongoClient.put('/goals/${goal.id}', goal.toMap());
    return response != null;
  }

  Future<bool> deleteGoal(String goalId) async {
    return await mongoClient.delete('/goals/$goalId');
  }

  Future<bool> deleteGoalsForUser(String userId) async {
    return await mongoClient.delete('/goals/user/$userId');
  }

  Future<List<DailyCalorieGoal>> getAllGoalsForUser(String userId) async {
    final response = await mongoClient.get('/goals/user/$userId');
    if (response != null && response['goals'] != null) {
      return (response['goals'] as List)
          .map((goal) => DailyCalorieGoal.fromMap(goal))
          .toList();
    }
    return [];
  }

  Future<bool> hasGoalForDate(String userId, DateTime date) async {
    final goal = await getGoalForDate(userId, date);
    return goal != null;
  }

  Future<double?> getAverageGoal(String userId, int days) async {
    // Calculate average from recent goals since backend doesn't have this endpoint
    final endDate = DateTime.now();
    final startDate = endDate.subtract(Duration(days: days));
    final goals = await getGoalsInRange(userId, startDate, endDate);
    
    if (goals.isEmpty) return null;
    
    final sum = goals.fold<double>(0, (sum, goal) => sum + goal.calorieTarget);
    return sum / goals.length;
  }
}