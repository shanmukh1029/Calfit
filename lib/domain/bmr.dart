import 'package:calfit/data/models/models.dart';

class BmrCalculator {
  // Mifflin-St Jeor Formula
  // male: BMR = 10*weight_kg + 6.25*height_cm - 5*age + 5
  // female: BMR = 10*weight_kg + 6.25*height_cm - 5*age - 161
  static double bmr({
    required Sex sex,
    required double weightKg,
    required double heightCm,
    required int ageYears,
  }) {
    final base = 10 * weightKg + 6.25 * heightCm - 5 * ageYears;
    if (sex == Sex.male) return base + 5;
    if (sex == Sex.female) return base - 161;
    // default to midpoint adjustment for 'other'
    return base - 78;
  }

  static double activityMultiplier(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary:
        return 1.2;
      case ActivityLevel.lightlyActive:
        return 1.375;
      case ActivityLevel.moderatelyActive:
        return 1.55;
      case ActivityLevel.veryActive:
        return 1.725;
      case ActivityLevel.extraActive:
        return 1.9;
    }
  }

  static int dailyCalorieGoal({
    required Sex sex,
    required double weightKg,
    required double heightCm,
    required int ageYears,
    required ActivityLevel activityLevel,
  }) {
    final base = bmr(
      sex: sex,
      weightKg: weightKg,
      heightCm: heightCm,
      ageYears: ageYears,
    );
    final total = base * activityMultiplier(activityLevel);
    return total.round();
  }
}
