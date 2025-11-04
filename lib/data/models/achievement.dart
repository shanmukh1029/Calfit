import 'package:equatable/equatable.dart';
import 'dart:convert';

enum AchievementType {
  streakMilestone,
  goalAchieved,
  perfectWeek,
  comeback,
  consistency
}

class Achievement extends Equatable {
  final String? id;
  final String userId;
  final String achievementId;
  final AchievementType type;
  final String title;
  final String description;
  final String emoji;
  final DateTime earnedAt;
  final Map<String, dynamic> metadata;

  const Achievement({
    this.id,
    required this.userId,
    required this.achievementId,
    required this.type,
    required this.title,
    required this.description,
    required this.emoji,
    required this.earnedAt,
    this.metadata = const {},
  });

  Achievement copyWith({
    String? id,
    String? userId,
    String? achievementId,
    AchievementType? type,
    String? title,
    String? description,
    String? emoji,
    DateTime? earnedAt,
    Map<String, dynamic>? metadata,
  }) {
    return Achievement(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      achievementId: achievementId ?? this.achievementId,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      emoji: emoji ?? this.emoji,
      earnedAt: earnedAt ?? this.earnedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'achievement_id': achievementId,
      'type': type.name,
      'title': title,
      'description': description,
      'emoji': emoji,
      'earned_at': earnedAt.toIso8601String(),
      'metadata': jsonEncode(metadata),
    };
  }

  factory Achievement.fromMap(Map<String, dynamic> map) {
    return Achievement(
      id: map['id']?.toString() ?? map['_id']?.toString(),
      userId: map['user_id'] ?? '',
      achievementId: map['achievement_id'] ?? '',
      type: AchievementType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => AchievementType.streakMilestone,
      ),
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      emoji: map['emoji'] ?? '🏆',
      earnedAt: DateTime.parse(map['earned_at']),
      metadata: map['metadata'] != null 
          ? Map<String, dynamic>.from(jsonDecode(map['metadata']))
          : {},
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        achievementId,
        type,
        title,
        description,
        emoji,
        earnedAt,
        metadata,
      ];
}

class UserStreakPreferences extends Equatable {
  final String? id;
  final String userId;
  final int streakFreezesPerWeek;
  final double goalToleranceCalories;
  final bool notificationsEnabled;
  final String? reminderTime; // HH:MM format
  final bool weeklySummaryEnabled;

  const UserStreakPreferences({
    this.id,
    required this.userId,
    this.streakFreezesPerWeek = 1,
    this.goalToleranceCalories = 50.0,
    this.notificationsEnabled = true,
    this.reminderTime,
    this.weeklySummaryEnabled = true,
  });

  UserStreakPreferences copyWith({
    String? id,
    String? userId,
    int? streakFreezesPerWeek,
    double? goalToleranceCalories,
    bool? notificationsEnabled,
    String? reminderTime,
    bool? weeklySummaryEnabled,
  }) {
    return UserStreakPreferences(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      streakFreezesPerWeek: streakFreezesPerWeek ?? this.streakFreezesPerWeek,
      goalToleranceCalories: goalToleranceCalories ?? this.goalToleranceCalories,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      weeklySummaryEnabled: weeklySummaryEnabled ?? this.weeklySummaryEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'streak_freezes_per_week': streakFreezesPerWeek,
      'goal_tolerance_calories': goalToleranceCalories,
      'notifications_enabled': notificationsEnabled ? 1 : 0,
      'reminder_time': reminderTime,
      'weekly_summary_enabled': weeklySummaryEnabled ? 1 : 0,
    };
  }

  factory UserStreakPreferences.fromMap(Map<String, dynamic> map) {
    return UserStreakPreferences(
      id: map['id']?.toString() ?? map['_id']?.toString(),
      userId: map['user_id'] ?? '',
      streakFreezesPerWeek: map['streak_freezes_per_week']?.toInt() ?? 1,
      goalToleranceCalories: map['goal_tolerance_calories']?.toDouble() ?? 50.0,
      notificationsEnabled: (map['notifications_enabled'] ?? 1) == 1,
      reminderTime: map['reminder_time'],
      weeklySummaryEnabled: (map['weekly_summary_enabled'] ?? 1) == 1,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        streakFreezesPerWeek,
        goalToleranceCalories,
        notificationsEnabled,
        reminderTime,
        weeklySummaryEnabled,
      ];
}