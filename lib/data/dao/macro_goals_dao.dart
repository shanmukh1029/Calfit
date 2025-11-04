import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/core/mongodb_config.dart';

class MacroGoalsDao {
  final MongoDBClient mongoClient;
  MacroGoalsDao(this.mongoClient);

  // Add a method with the name used in the controller
  Future<MacroGoals?> getMacroGoals(String userId) async {
    return await getByUserId(userId);
  }

  Future<String?> insert(MacroGoals macroGoals) async {
    final response = await mongoClient.post('/goals/macros', macroGoals.toMap());
    if (response != null && response['macroGoal'] != null) {
      return response['macroGoal']['_id'];
    }
    return null;
  }

  Future<MacroGoals?> getByUserId(String userId) async {
    final response = await mongoClient.get('/goals/macros');
    if (response != null && response['macroGoal'] != null) {
      return MacroGoals.fromMap(response['macroGoal']);
    }
    return null;
  }

  Future<bool> update(MacroGoals macroGoals) async {
    if (macroGoals.id == null) return false;
    final response = await mongoClient.put('/macro-goals/${macroGoals.id}', macroGoals.toMap());
    return response != null;
  }

  Future<bool> upsert(MacroGoals macroGoals) async {
    final existing = await getByUserId(macroGoals.userId);
    if (existing != null) {
      // Update existing record
      final updatedGoals = MacroGoals(
        id: existing.id,
        userId: macroGoals.userId,
        proteinGoalG: macroGoals.proteinGoalG,
        carbsGoalG: macroGoals.carbsGoalG,
        fatGoalG: macroGoals.fatGoalG,
        proteinPercentage: macroGoals.proteinPercentage,
        carbsPercentage: macroGoals.carbsPercentage,
        fatPercentage: macroGoals.fatPercentage,
        createdAt: existing.createdAt,
        updatedAt: DateTime.now(),
      );
      return await update(updatedGoals);
    } else {
      // Insert new record
      final id = await insert(macroGoals);
      return id != null;
    }
  }

  Future<bool> deleteByUserId(String userId) async {
    return await mongoClient.delete('/macro-goals/user/$userId');
  }
}

final macroGoalsDaoProvider = Provider<MacroGoalsDao>((ref) {
  final mongoClient = ref.watch(mongoDBProvider);
  return MacroGoalsDao(mongoClient);
});