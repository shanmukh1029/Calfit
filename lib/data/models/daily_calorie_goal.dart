import 'package:equatable/equatable.dart';

enum GoalSource {
  manual,
  bmrCalculated,
  recommended,
  imported
}

enum ActivityLevel {
  sedentary(multiplier: 1.2, label: 'Sedentary'),
  lightlyActive(multiplier: 1.375, label: 'Lightly Active'),
  moderatelyActive(multiplier: 1.55, label: 'Moderately Active'),
  veryActive(multiplier: 1.725, label: 'Very Active'),
  extraActive(multiplier: 1.9, label: 'Extra Active');
  
  const ActivityLevel({required this.multiplier, required this.label});
  final double multiplier;
  final String label;
}

enum WeightGoal {
  lose2lbs(-1000, 'Lose 2 lbs/week'),
  lose1lb(-500, 'Lose 1 lb/week'),
  maintain(0, 'Maintain weight'),
  gain1lb(500, 'Gain 1 lb/week'),
  gain2lbs(1000, 'Gain 2 lbs/week');
  
  const WeightGoal(this.calorieAdjustment, this.label);
  final int calorieAdjustment;
  final String label;
}

class DailyCalorieGoal extends Equatable {
  final String? id;
  final String userId;
  final DateTime date;
  final double calorieTarget;
  final GoalSource source;
  final double? bmrBased;
  final ActivityLevel? activityLevel;
  final WeightGoal? weightGoal;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DailyCalorieGoal({
    this.id,
    required this.userId,
    required this.date,
    required this.calorieTarget,
    required this.source,
    this.bmrBased,
    this.activityLevel,
    this.weightGoal,
    required this.createdAt,
    required this.updatedAt,
  });

  DailyCalorieGoal copyWith({
    String? id,
    String? userId,
    DateTime? date,
    double? calorieTarget,
    GoalSource? source,
    double? bmrBased,
    ActivityLevel? activityLevel,
    WeightGoal? weightGoal,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyCalorieGoal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      calorieTarget: calorieTarget ?? this.calorieTarget,
      source: source ?? this.source,
      bmrBased: bmrBased ?? this.bmrBased,
      activityLevel: activityLevel ?? this.activityLevel,
      weightGoal: weightGoal ?? this.weightGoal,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'date': date.toIso8601String().split('T')[0], // YYYY-MM-DD format
      'calorie_target': calorieTarget,
      'source': source.name,
      'bmr_based': bmrBased,
      'activity_level': activityLevel?.name,
      'weight_goal': weightGoal?.name,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory DailyCalorieGoal.fromMap(Map<String, dynamic> map) {
    return DailyCalorieGoal(
      id: map['id']?.toString() ?? map['_id']?.toString(),
      userId: map['user_id'] ?? '',
      date: DateTime.parse(map['date']),
      calorieTarget: map['calorie_target']?.toDouble() ?? 0.0,
      source: GoalSource.values.firstWhere(
        (e) => e.name == map['source'],
        orElse: () => GoalSource.manual,
      ),
      bmrBased: map['bmr_based']?.toDouble(),
      activityLevel: map['activity_level'] != null
          ? ActivityLevel.values.firstWhere(
              (e) => e.name == map['activity_level'],
              orElse: () => ActivityLevel.sedentary,
            )
          : null,
      weightGoal: map['weight_goal'] != null
          ? WeightGoal.values.firstWhere(
              (e) => e.name == map['weight_goal'],
              orElse: () => WeightGoal.maintain,
            )
          : null,
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        date,
        calorieTarget,
        source,
        bmrBased,
        activityLevel,
        weightGoal,
        createdAt,
        updatedAt,
      ];
}