import 'package:flutter_test/flutter_test.dart';
import 'package:calfit/domain/bmr.dart';
import 'package:calfit/data/models/models.dart';

void main() {
  test('BMR calculation (male)', () {
    final b = BmrCalculator.bmr(sex: Sex.male, weightKg: 70, heightCm: 175, ageYears: 30);
    expect(b, closeTo(10 * 70 + 6.25 * 175 - 5 * 30 + 5, 0.1));
  });

  test('Daily calorie goal applies activity factor', () {
    final goal = BmrCalculator.dailyCalorieGoal(
      sex: Sex.female,
      weightKg: 60,
      heightCm: 165,
      ageYears: 28,
      activityLevel: ActivityLevel.moderatelyActive,
    );
    final base = BmrCalculator.bmr(sex: Sex.female, weightKg: 60, heightCm: 165, ageYears: 28);
    expect(goal, (base * 1.55).round());
  });
}
