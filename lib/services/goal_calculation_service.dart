import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calfit/data/models/daily_calorie_goal.dart';
import 'package:calfit/data/models/models.dart' hide ActivityLevel;
import 'package:calfit/data/dao/daily_calorie_goal_dao.dart';
import 'package:calfit/core/mongodb_config.dart';

enum Gender { male, female }

class GoalCalculationService {
  final DailyCalorieGoalDao _goalDao;

  GoalCalculationService(this._goalDao);

  /// Calculate BMR using Mifflin-St Jeor equation
  double calculateBMR({
    required double weightKg,
    required double heightCm,
    required int ageYears,
    required Gender gender,
  }) {
    if (gender == Gender.male) {
      return 10 * weightKg + 6.25 * heightCm - 5 * ageYears + 5;
    } else {
      return 10 * weightKg + 6.25 * heightCm - 5 * ageYears - 161;
    }
  }

  /// Calculate Total Daily Energy Expenditure
  double calculateTDEE(double bmr, ActivityLevel activityLevel) {
    return bmr * activityLevel.multiplier;
  }

  /// Calculate daily calorie goal adjusted for weight goals
  double calculateDailyCalorieGoal({
    required double tdee,
    required WeightGoal weightGoal,
  }) {
    final adjustedCalories = tdee + weightGoal.calorieAdjustment;
    
    // Ensure goal is within reasonable bounds
    if (adjustedCalories < 1000) return 1000;
    if (adjustedCalories > 5000) return 5000;
    
    return adjustedCalories;
  }

  /// Calculate age from birthdate
  int calculateAge(DateTime? birthdate) {
    if (birthdate == null) return 30; // Default age
    final now = DateTime.now();
    int age = now.year - birthdate.year;
    if (now.month < birthdate.month || 
        (now.month == birthdate.month && now.day < birthdate.day)) {
      age--;
    }
    return age;
  }

  /// Generate recommended goal based on user profile
  Future<DailyCalorieGoal> generateRecommendedGoal({
    required String userId,
    required UserProfile profile,
    required ActivityLevel activityLevel,
    required WeightGoal weightGoal,
  }) async {
    // Convert Sex enum to Gender enum
    final gender = profile.sex == Sex.male ? Gender.male : Gender.female;
    
    // Calculate age from birthdate
    final ageYears = calculateAge(profile.birthdate);
    
    // Calculate BMR
    final bmr = calculateBMR(
      weightKg: profile.weightKg,
      heightCm: profile.heightCm,
      ageYears: ageYears,
      gender: gender,
    );

    // Calculate TDEE
    final tdee = calculateTDEE(bmr, activityLevel);

    // Calculate final goal with weight adjustment
    final calorieTarget = calculateDailyCalorieGoal(
      tdee: tdee,
      weightGoal: weightGoal,
    );

    final now = DateTime.now();
    return DailyCalorieGoal(
      userId: userId,
      date: now,
      calorieTarget: calorieTarget,
      source: GoalSource.bmrCalculated,
      bmrBased: bmr,
      activityLevel: activityLevel,
      weightGoal: weightGoal,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Save or update goal for user
  Future<void> updateGoalForUser(String userId, DailyCalorieGoal goal) async {
    final existingGoal = await _goalDao.getGoalForDate(userId, goal.date);
    
    if (existingGoal != null) {
      await _goalDao.updateGoal(goal.copyWith(
        id: existingGoal.id,
        updatedAt: DateTime.now(),
      ));
    } else {
      await _goalDao.insertGoal(goal);
    }
  }

  /// Get goal for specific date, with fallback to latest goal
  Future<DailyCalorieGoal?> getGoalForDate(String userId, DateTime date) async {
    // First try to get goal for specific date
    var goal = await _goalDao.getGoalForDate(userId, date);
    
    // If no goal for that date, get the latest goal and apply it
    if (goal == null) {
      final latestGoal = await _goalDao.getLatestGoal(userId);
      if (latestGoal != null) {
        // Create a new goal for the requested date based on latest goal
        goal = latestGoal.copyWith(
          id: null,
          date: date,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        // Save this goal for the date
        await _goalDao.insertGoal(goal);
      }
    }
    
    return goal;
  }

  /// Get current goal for user
  Future<DailyCalorieGoal?> getCurrentGoal(String userId) async {
    return await getGoalForDate(userId, DateTime.now());
  }

  /// Set manual goal for user
  Future<void> setManualGoal({
    required String userId,
    required double calorieTarget,
    DateTime? date,
  }) async {
    final goalDate = date ?? DateTime.now();
    final now = DateTime.now();
    
    final goal = DailyCalorieGoal(
      userId: userId,
      date: goalDate,
      calorieTarget: calorieTarget,
      source: GoalSource.manual,
      createdAt: now,
      updatedAt: now,
    );

    await updateGoalForUser(userId, goal);
  }

  /// Update goal for future dates only
  Future<void> updateGoalForFutureDates({
    required String userId,
    required DailyCalorieGoal newGoal,
  }) async {
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));
    
    // Apply the new goal starting from tomorrow
    final futureGoal = newGoal.copyWith(
      date: tomorrow,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    await updateGoalForUser(userId, futureGoal);
  }

  /// Get goal history for user
  Future<List<DailyCalorieGoal>> getGoalHistory(
    String userId, {
    int days = 30,
  }) async {
    final endDate = DateTime.now();
    final startDate = endDate.subtract(Duration(days: days));
    
    return await _goalDao.getGoalsInRange(userId, startDate, endDate);
  }

  /// Check if goal is reasonable based on user profile
  bool isGoalReasonable({
    required double calorieTarget,
    required UserProfile profile,
  }) {
    // Basic reasonableness checks
    if (calorieTarget < 1000 || calorieTarget > 5000) {
      return false;
    }

    // Calculate BMR for comparison
    final gender = profile.sex == Sex.male ? Gender.male : Gender.female;
    final ageYears = calculateAge(profile.birthdate);
    final bmr = calculateBMR(
      weightKg: profile.weightKg,
      heightCm: profile.heightCm,
      ageYears: ageYears,
      gender: gender,
    );

    // Goal should not be less than 80% of BMR (too restrictive)
    if (calorieTarget < bmr * 0.8) {
      return false;
    }

    // Goal should not be more than 3x BMR (too excessive)
    if (calorieTarget > bmr * 3.0) {
      return false;
    }

    return true;
  }

  /// Get goal adjustment recommendation based on achievement patterns
  Future<double?> getGoalAdjustmentRecommendation(String userId) async {
    // Get recent achievement data to suggest adjustments
    final recentGoals = await getGoalHistory(userId, days: 14);
    
    if (recentGoals.length < 7) {
      return null; // Not enough data
    }

    // This would integrate with streak data to analyze if goals are too easy/hard
    // For now, return null (no recommendation)
    return null;
  }

  /// Validate goal input
  String? validateGoalInput(double calorieTarget) {
    if (calorieTarget < 1000) {
      return 'Calorie goal must be at least 1000 calories per day';
    }
    if (calorieTarget > 5000) {
      return 'Calorie goal must not exceed 5000 calories per day';
    }
    return null;
  }
}

// Provider for the goal calculation service
final goalCalculationServiceProvider = Provider<GoalCalculationService>((ref) {
  final mongoClient = ref.watch(mongoDBProvider);
  return GoalCalculationService(DailyCalorieGoalDao(mongoClient));
});

// Provider for current user goal
final currentGoalProvider = FutureProvider.family<DailyCalorieGoal?, String>((ref, userId) async {
  final service = ref.watch(goalCalculationServiceProvider);
  return await service.getCurrentGoal(userId);
});

// Provider for goal for specific date
final goalForDateProvider = FutureProvider.family<DailyCalorieGoal?, ({String userId, DateTime date})>((ref, params) async {
  final service = ref.watch(goalCalculationServiceProvider);
  return await service.getGoalForDate(params.userId, params.date);
});