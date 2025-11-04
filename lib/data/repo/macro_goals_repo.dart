import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calfit/data/dao/macro_goals_dao.dart';
import 'package:calfit/core/mongodb_config.dart';
import 'package:calfit/data/models/models.dart';

final macroGoalsRepositoryProvider = Provider<MacroGoalsRepository>((ref) {
  return MacroGoalsRepository(ref);
});

class MacroGoalsRepository {
  final Ref _ref;
  MacroGoalsRepository(this._ref);

  Future<MacroGoals?> getMacroGoals(String userId) async {
    final mongoClient = _ref.read(mongoDBProvider);
    final dao = MacroGoalsDao(mongoClient);
    return await dao.getByUserId(userId);
  }

  Future<bool> saveMacroGoals(MacroGoals macroGoals) async {
    final mongoClient = _ref.read(mongoDBProvider);
    final dao = MacroGoalsDao(mongoClient);
    return await dao.upsert(macroGoals);
  }

  Future<MacroGoals> createDefaultMacroGoals(String userId, int dailyCalories) async {
    // Default macro split: 30% protein, 40% carbs, 30% fat
    const proteinPercentage = 0.30;
    const carbsPercentage = 0.40;
    const fatPercentage = 0.30;

    // Calculate grams (protein and carbs = 4 cal/g, fat = 9 cal/g)
    final proteinGoalG = (dailyCalories * proteinPercentage) / 4;
    final carbsGoalG = (dailyCalories * carbsPercentage) / 4;
    final fatGoalG = (dailyCalories * fatPercentage) / 9;

    final macroGoals = MacroGoals(
      userId: userId,
      proteinGoalG: proteinGoalG,
      carbsGoalG: carbsGoalG,
      fatGoalG: fatGoalG,
      proteinPercentage: proteinPercentage,
      carbsPercentage: carbsPercentage,
      fatPercentage: fatPercentage,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await saveMacroGoals(macroGoals);
    return macroGoals;
  }

  Future<MacroGoals> updateMacroPercentages(
    String userId,
    int dailyCalories,
    double proteinPercentage,
    double carbsPercentage,
    double fatPercentage,
  ) async {
    // Validate percentages add up to 100%
    final total = proteinPercentage + carbsPercentage + fatPercentage;
    if ((total - 1.0).abs() > 0.01) {
      throw ArgumentError('Macro percentages must add up to 100%');
    }

    // Calculate grams
    final proteinGoalG = (dailyCalories * proteinPercentage) / 4;
    final carbsGoalG = (dailyCalories * carbsPercentage) / 4;
    final fatGoalG = (dailyCalories * fatPercentage) / 9;

    final macroGoals = MacroGoals(
      userId: userId,
      proteinGoalG: proteinGoalG,
      carbsGoalG: carbsGoalG,
      fatGoalG: fatGoalG,
      proteinPercentage: proteinPercentage,
      carbsPercentage: carbsPercentage,
      fatPercentage: fatPercentage,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await saveMacroGoals(macroGoals);
    return macroGoals;
  }

  Future<bool> deleteMacroGoals(String userId) async {
    final mongoClient = _ref.read(mongoDBProvider);
    final dao = MacroGoalsDao(mongoClient);
    return await dao.deleteByUserId(userId);
  }
}