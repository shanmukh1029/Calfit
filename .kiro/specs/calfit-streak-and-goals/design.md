# CalFit Streak and Goals - Technical Design Document

## Overview

This design document outlines the technical architecture for implementing streak tracking and daily calorie goal features in CalFit. The design focuses on creating motivational features that encourage consistent usage while providing clear progress indicators and flexible goal management.

## Architecture

### High-Level System Architecture

```mermaid
graph TB
    subgraph "Presentation Layer"
        A[Goal Progress Widget]
        B[Streak Counter Widget]
        C[Goal Settings Screen]
        D[Achievement Notifications]
        E[History Calendar View]
    end
    
    subgraph "Business Logic Layer"
        F[Goal Calculation Service]
        G[Streak Tracking Service]
        H[Achievement Engine]
        I[Notification Service]
        J[BMR Calculator]
    end
    
    subgraph "Data Layer"
        K[Goals Database]
        L[Streak Records]
        M[Achievement Cache]
        N[User Preferences]
    end
    
    A --> F
    B --> G
    C --> F
    D --> H
    E --> G
    
    F --> K
    G --> L
    H --> M
    I --> N
    J --> F
    
    F --> G
    G --> H
```

## Components and Interfaces

### 1. Goal Management System

#### Daily Calorie Goal Model
```dart
class DailyCalorieGoal {
  final int id;
  final String userId;
  final DateTime date;
  final double calorieTarget;
  final GoalSource source; // manual, calculated, recommended
  final double? bmrBased;
  final ActivityLevel? activityLevel;
  final WeightGoal? weightGoal; // maintain, lose, gain
  final DateTime createdAt;
  final DateTime updatedAt;
}

enum GoalSource {
  manual,
  bmrCalculated,
  recommended,
  imported
}

enum ActivityLevel {
  sedentary(multiplier: 1.2),
  lightlyActive(multiplier: 1.375),
  moderatelyActive(multiplier: 1.55),
  veryActive(multiplier: 1.725),
  extraActive(multiplier: 1.9);
  
  const ActivityLevel({required this.multiplier});
  final double multiplier;
}

enum WeightGoal {
  lose2lbs(-1000), // 2 lbs per week deficit
  lose1lb(-500),   // 1 lb per week deficit
  maintain(0),     // maintenance calories
  gain1lb(500),    // 1 lb per week surplus
  gain2lbs(1000);  // 2 lbs per week surplus
  
  const WeightGoal(this.calorieAdjustment);
  final int calorieAdjustment;
}
```

#### Goal Calculation Service
```dart
class GoalCalculationService {
  // BMR calculation using Mifflin-St Jeor equation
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
  
  // Total Daily Energy Expenditure
  double calculateTDEE(double bmr, ActivityLevel activityLevel) {
    return bmr * activityLevel.multiplier;
  }
  
  // Adjusted calories for weight goals
  double calculateDailyCalorieGoal({
    required double tdee,
    required WeightGoal weightGoal,
  }) {
    return tdee + weightGoal.calorieAdjustment;
  }
  
  Future<DailyCalorieGoal> generateRecommendedGoal(String userId);
  Future<void> updateGoalForUser(String userId, DailyCalorieGoal goal);
  Future<DailyCalorieGoal?> getGoalForDate(String userId, DateTime date);
}
```

### 2. Streak Tracking System

#### Streak Record Model
```dart
class StreakRecord {
  final int id;
  final String userId;
  final DateTime date;
  final bool goalAchieved;
  final double caloriesConsumed;
  final double calorieTarget;
  final double variance; // difference from target
  final bool streakFreezeUsed;
  final StreakStatus status;
}

enum StreakStatus {
  achieved,     // within tolerance of goal
  missed,       // outside tolerance
  frozen,       // streak freeze used
  noGoal        // no goal set for this date
}

class StreakSummary {
  final int currentStreak;
  final int longestStreak;
  final int totalAchievementDays;
  final DateTime? lastAchievementDate;
  final int streakFreezesAvailable;
  final int streakFreezesUsed;
  final List<StreakMilestone> milestonesReached;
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
```

#### Streak Tracking Service
```dart
class StreakTrackingService {
  static const double goalToleranceCalories = 50.0;
  static const int maxStreakFreezesPerWeek = 1;
  
  Future<StreakSummary> getCurrentStreak(String userId);
  
  Future<bool> checkGoalAchievement({
    required String userId,
    required DateTime date,
    required double caloriesConsumed,
    required double calorieTarget,
  }) {
    final variance = (caloriesConsumed - calorieTarget).abs();
    return variance <= goalToleranceCalories;
  }
  
  Future<void> updateDailyStreak({
    required String userId,
    required DateTime date,
    required double caloriesConsumed,
    required double calorieTarget,
  });
  
  Future<bool> canUseStreakFreeze(String userId, DateTime date);
  Future<void> useStreakFreeze(String userId, DateTime date);
  
  Future<List<StreakMilestone>> checkMilestones(int currentStreak);
}
```

### 3. Progress Visualization Components

#### Goal Progress Widget
```dart
class GoalProgressWidget extends ConsumerWidget {
  final DateTime date;
  final bool showDetails;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalProgress = ref.watch(goalProgressProvider(date));
    
    return goalProgress.when(
      data: (progress) => _buildProgressBar(progress),
      loading: () => _buildLoadingState(),
      error: (error, stack) => _buildErrorState(),
    );
  }
  
  Widget _buildProgressBar(GoalProgress progress) {
    return Column(
      children: [
        LinearProgressIndicator(
          value: progress.progressPercentage,
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(
            _getProgressColor(progress.progressPercentage),
          ),
        ),
        SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${progress.caloriesConsumed.toInt()} cal'),
            Text('Goal: ${progress.calorieTarget.toInt()} cal'),
          ],
        ),
        if (progress.isOverTarget)
          Text(
            '+${progress.overageAmount.toInt()} cal over',
            style: TextStyle(color: Colors.orange),
          ),
      ],
    );
  }
  
  Color _getProgressColor(double percentage) {
    if (percentage >= 0.9 && percentage <= 1.1) return Colors.green;
    if (percentage > 1.1) return Colors.orange;
    return Colors.blue;
  }
}

class GoalProgress {
  final double caloriesConsumed;
  final double calorieTarget;
  final double progressPercentage;
  final bool isOverTarget;
  final double overageAmount;
  final bool goalAchieved;
  
  GoalProgress({
    required this.caloriesConsumed,
    required this.calorieTarget,
  }) : progressPercentage = caloriesConsumed / calorieTarget,
       isOverTarget = caloriesConsumed > calorieTarget,
       overageAmount = math.max(0, caloriesConsumed - calorieTarget),
       goalAchieved = (caloriesConsumed - calorieTarget).abs() <= 50;
}
```

#### Streak Counter Widget
```dart
class StreakCounterWidget extends ConsumerWidget {
  final bool showMilestones;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakSummary = ref.watch(streakSummaryProvider);
    
    return streakSummary.when(
      data: (summary) => _buildStreakDisplay(summary),
      loading: () => _buildLoadingState(),
      error: (error, stack) => _buildErrorState(),
    );
  }
  
  Widget _buildStreakDisplay(StreakSummary summary) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange[400]!, Colors.red[400]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.local_fire_department, 
                   color: Colors.white, size: 32),
              SizedBox(width: 8),
              Text(
                '${summary.currentStreak}',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Text(
            summary.currentStreak == 1 ? 'Day Streak' : 'Days Streak',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          if (showMilestones && summary.milestonesReached.isNotEmpty)
            _buildMilestoneIndicator(summary.milestonesReached.last),
        ],
      ),
    );
  }
  
  Widget _buildMilestoneIndicator(StreakMilestone milestone) {
    return Container(
      margin: EdgeInsets.only(top: 8),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${milestone.emoji} ${milestone.title}',
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
```

### 4. Achievement and Notification System

#### Achievement Engine
```dart
class AchievementEngine {
  Future<List<Achievement>> checkAchievements({
    required String userId,
    required StreakSummary streakSummary,
    required GoalProgress todayProgress,
  });
  
  Future<void> triggerAchievement(Achievement achievement);
}

class Achievement {
  final String id;
  final AchievementType type;
  final String title;
  final String description;
  final String emoji;
  final DateTime earnedAt;
  final Map<String, dynamic> metadata;
}

enum AchievementType {
  streakMilestone,
  goalAchieved,
  perfectWeek,
  comeback,
  consistency
}
```

#### Notification Service
```dart
class GoalNotificationService {
  Future<void> scheduleGoalReminders(String userId);
  
  Future<void> sendGoalAchievedNotification({
    required String userId,
    required double caloriesConsumed,
    required double calorieTarget,
  });
  
  Future<void> sendStreakMilestoneNotification({
    required String userId,
    required StreakMilestone milestone,
    required int currentStreak,
  });
  
  Future<void> sendLateProgressReminder({
    required String userId,
    required double currentProgress,
    required double remainingCalories,
  });
  
  Future<void> sendWeeklyStreakSummary({
    required String userId,
    required StreakSummary summary,
  });
}
```

## Data Models

### Database Schema Updates

#### Daily Calorie Goals Table
```sql
CREATE TABLE daily_calorie_goals (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL,
  date TEXT NOT NULL, -- YYYY-MM-DD format
  calorie_target REAL NOT NULL,
  source TEXT NOT NULL, -- manual, calculated, recommended
  bmr_based REAL,
  activity_level TEXT,
  weight_goal TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users (id),
  UNIQUE(user_id, date)
);
```

#### Streak Records Table
```sql
CREATE TABLE streak_records (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL,
  date TEXT NOT NULL, -- YYYY-MM-DD format
  goal_achieved BOOLEAN NOT NULL,
  calories_consumed REAL NOT NULL,
  calorie_target REAL NOT NULL,
  variance REAL NOT NULL,
  streak_freeze_used BOOLEAN DEFAULT FALSE,
  status TEXT NOT NULL, -- achieved, missed, frozen, noGoal
  created_at TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users (id),
  UNIQUE(user_id, date)
);
```

#### User Streak Preferences Table
```sql
CREATE TABLE user_streak_preferences (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL UNIQUE,
  streak_freezes_per_week INTEGER DEFAULT 1,
  goal_tolerance_calories REAL DEFAULT 50.0,
  notifications_enabled BOOLEAN DEFAULT TRUE,
  reminder_time TEXT, -- HH:MM format
  weekly_summary_enabled BOOLEAN DEFAULT TRUE,
  FOREIGN KEY (user_id) REFERENCES users (id)
);
```

#### Achievements Table
```sql
CREATE TABLE achievements (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL,
  achievement_id TEXT NOT NULL,
  type TEXT NOT NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  emoji TEXT NOT NULL,
  earned_at TEXT NOT NULL,
  metadata TEXT, -- JSON string
  FOREIGN KEY (user_id) REFERENCES users (id),
  UNIQUE(user_id, achievement_id)
);
```

## Error Handling

### Goal Calculation Errors
```dart
class GoalCalculationException implements Exception {
  final String message;
  final GoalCalculationError errorType;
  
  const GoalCalculationException(this.message, this.errorType);
}

enum GoalCalculationError {
  invalidUserProfile,
  missingRequiredData,
  calculationFailed,
  unreasonableGoal
}
```

### Streak Tracking Errors
```dart
class StreakTrackingException implements Exception {
  final String message;
  final StreakTrackingError errorType;
  
  const StreakTrackingException(this.message, this.errorType);
}

enum StreakTrackingError {
  dataInconsistency,
  dateCalculationError,
  streakFreezeUnavailable,
  historicalDataMissing
}
```

## Testing Strategy

### Unit Tests
- BMR and TDEE calculation accuracy
- Streak calculation logic with various scenarios
- Goal achievement determination with tolerance
- Achievement trigger conditions
- Notification scheduling logic

### Integration Tests
- Goal setting and retrieval workflow
- Streak tracking across multiple days
- Real-time progress updates
- Achievement system integration
- Notification delivery

### User Acceptance Tests
- Goal setting user experience
- Streak visualization accuracy
- Achievement celebration flow
- Progress tracking responsiveness
- Historical data viewing

## Implementation Phases

### Phase 1: Core Goal System (Week 1)
- Implement goal calculation service
- Create goal database schema and DAOs
- Build basic goal setting interface
- Add BMR/TDEE calculation

### Phase 2: Progress Tracking (Week 2)
- Create goal progress widget
- Implement real-time progress updates
- Add progress visualization
- Connect with existing food logging

### Phase 3: Streak Tracking (Week 3)
- Implement streak tracking service
- Create streak database schema
- Build streak counter widget
- Add streak calculation logic

### Phase 4: Achievements and Notifications (Week 4)
- Create achievement engine
- Implement notification service
- Add milestone celebrations
- Build achievement display

### Phase 5: Integration and Polish (Week 5)
- Integrate all components
- Add historical views
- Implement streak freeze system
- Polish UI and animations

## Performance Considerations

### Efficient Calculations
- Cache BMR calculations for user profiles
- Batch streak calculations for historical data
- Optimize database queries for date ranges
- Use efficient progress calculation algorithms

### Real-time Updates
- Implement reactive state management
- Use efficient widget rebuilding strategies
- Cache frequently accessed data
- Minimize database operations

This design provides a comprehensive foundation for implementing motivational streak tracking and goal management features that will enhance user engagement and help build consistent healthy habits.