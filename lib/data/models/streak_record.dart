import 'package:equatable/equatable.dart';

enum StreakStatus {
  achieved,     // within tolerance of goal
  missed,       // outside tolerance
  frozen,       // streak freeze used
  noGoal        // no goal set for this date
}

class StreakRecord extends Equatable {
  final String? id;
  final String userId;
  final DateTime date;
  final bool goalAchieved;
  final double caloriesConsumed;
  final double calorieTarget;
  final double variance; // difference from target
  final bool streakFreezeUsed;
  final StreakStatus status;
  final DateTime createdAt;

  const StreakRecord({
    this.id,
    required this.userId,
    required this.date,
    required this.goalAchieved,
    required this.caloriesConsumed,
    required this.calorieTarget,
    required this.variance,
    this.streakFreezeUsed = false,
    required this.status,
    required this.createdAt,
  });

  StreakRecord copyWith({
    String? id,
    String? userId,
    DateTime? date,
    bool? goalAchieved,
    double? caloriesConsumed,
    double? calorieTarget,
    double? variance,
    bool? streakFreezeUsed,
    StreakStatus? status,
    DateTime? createdAt,
  }) {
    return StreakRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      goalAchieved: goalAchieved ?? this.goalAchieved,
      caloriesConsumed: caloriesConsumed ?? this.caloriesConsumed,
      calorieTarget: calorieTarget ?? this.calorieTarget,
      variance: variance ?? this.variance,
      streakFreezeUsed: streakFreezeUsed ?? this.streakFreezeUsed,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'date': date.toIso8601String().split('T')[0], // YYYY-MM-DD format
      'goal_achieved': goalAchieved ? 1 : 0,
      'calories_consumed': caloriesConsumed,
      'calorie_target': calorieTarget,
      'variance': variance,
      'streak_freeze_used': streakFreezeUsed ? 1 : 0,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory StreakRecord.fromMap(Map<String, dynamic> map) {
    return StreakRecord(
      id: map['id']?.toString() ?? map['_id']?.toString(),
      userId: map['user_id'] ?? '',
      date: DateTime.parse(map['date']),
      goalAchieved: (map['goal_achieved'] ?? 0) == 1,
      caloriesConsumed: map['calories_consumed']?.toDouble() ?? 0.0,
      calorieTarget: map['calorie_target']?.toDouble() ?? 0.0,
      variance: map['variance']?.toDouble() ?? 0.0,
      streakFreezeUsed: (map['streak_freeze_used'] ?? 0) == 1,
      status: StreakStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => StreakStatus.noGoal,
      ),
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        date,
        goalAchieved,
        caloriesConsumed,
        calorieTarget,
        variance,
        streakFreezeUsed,
        status,
        createdAt,
      ];
}

enum StreakMilestone {
  week1(7, "First Week!", "🔥"),
  week2(14, "Two Weeks Strong!", "💪"),
  month1(30, "One Month Champion!", "🏆"),
  month2(60, "Two Month Warrior!", "⚡"),
  month3(100, "100 Day Legend!", "👑");
  
  const StreakMilestone(this.days, this.title, this.emoji);
  final int days;
  final String title;
  final String emoji;
}

class StreakSummary extends Equatable {
  final int currentStreak;
  final int longestStreak;
  final int totalAchievementDays;
  final DateTime? lastAchievementDate;
  final int streakFreezesAvailable;
  final int streakFreezesUsed;
  final List<StreakMilestone> milestonesReached;

  const StreakSummary({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalAchievementDays,
    this.lastAchievementDate,
    required this.streakFreezesAvailable,
    required this.streakFreezesUsed,
    required this.milestonesReached,
  });

  StreakSummary copyWith({
    int? currentStreak,
    int? longestStreak,
    int? totalAchievementDays,
    DateTime? lastAchievementDate,
    int? streakFreezesAvailable,
    int? streakFreezesUsed,
    List<StreakMilestone>? milestonesReached,
  }) {
    return StreakSummary(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      totalAchievementDays: totalAchievementDays ?? this.totalAchievementDays,
      lastAchievementDate: lastAchievementDate ?? this.lastAchievementDate,
      streakFreezesAvailable: streakFreezesAvailable ?? this.streakFreezesAvailable,
      streakFreezesUsed: streakFreezesUsed ?? this.streakFreezesUsed,
      milestonesReached: milestonesReached ?? this.milestonesReached,
    );
  }

  @override
  List<Object?> get props => [
        currentStreak,
        longestStreak,
        totalAchievementDays,
        lastAchievementDate,
        streakFreezesAvailable,
        streakFreezesUsed,
        milestonesReached,
      ];
}