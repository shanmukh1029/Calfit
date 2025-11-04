# CalFit Streak and Goals - Requirements Document

## Introduction

This specification outlines the implementation of streak tracking and daily calorie goal features for CalFit. These features will enhance user motivation and provide clear targets for daily nutrition tracking, helping users build consistent healthy eating habits and achieve their fitness goals.

## Glossary

- **CalFit_System**: The main CalFit mobile application
- **Streak_Tracker**: System component that monitors consecutive days of goal achievement
- **Daily_Calorie_Goal**: User-defined target for daily caloric intake
- **Goal_Achievement**: Status indicating whether daily calorie target was met
- **Streak_Counter**: Visual component displaying current consecutive achievement days
- **Goal_Progress_Bar**: Visual indicator showing daily calorie progress toward target
- **Motivation_System**: Collection of features designed to encourage consistent app usage
- **Achievement_Badge**: Visual reward for reaching streak milestones

## Requirements

### Requirement 1: Daily Calorie Goal Setting

**User Story:** As a CalFit user, I want to set a daily calorie goal so that I have a clear target to work toward each day.

#### Acceptance Criteria

1. WHEN the user accesses profile settings, THE CalFit_System SHALL provide an option to set daily calorie goals
2. WHEN setting calorie goals, THE CalFit_System SHALL allow input between 1000 and 5000 calories per day
3. WHEN calorie goals are saved, THE CalFit_System SHALL store the goal with the current date for historical tracking
4. WHEN goals are updated, THE CalFit_System SHALL apply new goals to future dates while preserving historical goals
5. WHERE automatic goal calculation is preferred, THE CalFit_System SHALL calculate goals based on user profile data (age, weight, height, activity level)

### Requirement 2: Daily Calorie Progress Tracking

**User Story:** As a user, I want to see my progress toward my daily calorie goal so that I know how much more I need to eat or if I've exceeded my target.

#### Acceptance Criteria

1. WHEN the home screen loads, THE Goal_Progress_Bar SHALL display current calories consumed versus daily goal
2. WHEN food entries are added, THE CalFit_System SHALL update calorie progress in real-time
3. WHEN daily goal is reached, THE Goal_Progress_Bar SHALL change color to indicate achievement
4. WHEN daily goal is exceeded, THE Goal_Progress_Bar SHALL show overflow amount and change to warning color
5. WHEN viewing historical dates, THE CalFit_System SHALL show goal progress for that specific date

### Requirement 3: Streak Tracking System

**User Story:** As a user, I want to see how many consecutive days I've met my calorie goals so that I can track my dedication and consistency.

#### Acceptance Criteria

1. WHEN daily calorie goal is achieved, THE Streak_Tracker SHALL increment the current streak counter
2. WHEN daily calorie goal is not met, THE Streak_Tracker SHALL reset the current streak to zero
3. WHEN the home screen displays, THE Streak_Counter SHALL show the current consecutive achievement days
4. WHEN calculating streaks, THE CalFit_System SHALL consider goals met if calories are within 50 calories of target (above or below)
5. WHILE maintaining streaks, THE CalFit_System SHALL track the longest streak achieved for historical reference

### Requirement 4: Streak Visualization and Motivation

**User Story:** As a user, I want to see visual indicators of my streak progress and receive encouragement so that I stay motivated to maintain my healthy habits.

#### Acceptance Criteria

1. WHEN displaying streak information, THE Streak_Counter SHALL show current streak with flame or similar motivational icon
2. WHEN reaching streak milestones (7, 14, 30, 60, 100 days), THE CalFit_System SHALL display Achievement_Badge notifications
3. WHEN streak is at risk (late in day with low calories), THE Motivation_System SHALL show encouraging reminders
4. WHEN streak is broken, THE CalFit_System SHALL show supportive message and encourage starting fresh
5. WHEN viewing profile, THE CalFit_System SHALL display streak statistics including current, longest, and total achievement days

### Requirement 5: Goal Achievement History

**User Story:** As a user, I want to see my historical goal achievement so that I can understand my patterns and celebrate my progress over time.

#### Acceptance Criteria

1. WHEN viewing history screen, THE CalFit_System SHALL display calendar view with goal achievement indicators
2. WHEN a date had goal achievement, THE CalFit_System SHALL mark that date with success indicator
3. WHEN a date had goal failure, THE CalFit_System SHALL mark that date with neutral indicator
4. WHEN tapping historical dates, THE CalFit_System SHALL show detailed goal vs actual calories for that day
5. WHEN viewing weekly or monthly summaries, THE CalFit_System SHALL show achievement percentage and streak information

### Requirement 6: Smart Goal Recommendations

**User Story:** As a user, I want the app to suggest appropriate calorie goals based on my profile and activity so that I don't have to calculate complex nutrition requirements myself.

#### Acceptance Criteria

1. WHEN setting up initial goals, THE CalFit_System SHALL calculate recommended daily calories using BMR and activity level
2. WHEN user profile changes (weight, activity level), THE CalFit_System SHALL suggest goal adjustments
3. WHEN goal achievement is consistently too easy or difficult, THE CalFit_System SHALL recommend goal modifications
4. WHEN displaying recommendations, THE CalFit_System SHALL explain the calculation basis and allow user override
5. WHERE weight loss goals exist, THE CalFit_System SHALL adjust calorie recommendations to create appropriate deficit

### Requirement 7: Streak Recovery and Flexibility

**User Story:** As a user, I want some flexibility in streak tracking so that occasional off days don't completely derail my progress and motivation.

#### Acceptance Criteria

1. WHERE streak freeze feature is enabled, THE CalFit_System SHALL allow one "free" missed day per week without breaking streak
2. WHEN using streak freeze, THE CalFit_System SHALL clearly indicate the freeze was used and show remaining freezes
3. WHEN multiple consecutive days are missed, THE Streak_Tracker SHALL reset regardless of available freezes
4. WHEN streak freeze is used, THE CalFit_System SHALL encourage getting back on track the following day
5. WHERE premium features exist, THE CalFit_System SHALL offer additional streak protection options

### Requirement 8: Daily Goal Notifications

**User Story:** As a user, I want to receive helpful notifications about my daily goal progress so that I can stay on track throughout the day.

#### Acceptance Criteria

1. WHEN daily progress is below 50% by evening, THE CalFit_System SHALL send encouraging notification to log more food
2. WHEN daily goal is achieved, THE CalFit_System SHALL send congratulatory notification
3. WHEN streak milestone is reached, THE CalFit_System SHALL send celebration notification with achievement details
4. WHEN streak is at risk late in day, THE CalFit_System SHALL send gentle reminder notification
5. WHERE notification preferences allow, THE CalFit_System SHALL send weekly streak summary notifications

### Requirement 9: Goal Adjustment and Flexibility

**User Story:** As a user, I want to easily adjust my calorie goals when my needs change so that my targets remain realistic and achievable.

#### Acceptance Criteria

1. WHEN accessing goal settings, THE CalFit_System SHALL show current goal with easy adjustment options
2. WHEN goals are modified, THE CalFit_System SHALL ask whether to apply changes to current day or future days only
3. WHEN temporary goal changes are needed, THE CalFit_System SHALL allow one-time daily goal overrides
4. WHEN returning from vacation or illness, THE CalFit_System SHALL offer to reset streak tracking with fresh start
5. WHERE different goals are needed for different days, THE CalFit_System SHALL support custom weekly goal patterns

### Requirement 10: Integration with Existing Features

**User Story:** As a user, I want streak and goal features to work seamlessly with existing CalFit functionality so that my experience remains smooth and integrated.

#### Acceptance Criteria

1. WHEN viewing macro circles, THE CalFit_System SHALL also display calorie goal progress prominently
2. WHEN using enhanced camera features, THE CalFit_System SHALL update goal progress as food is logged
3. WHEN viewing activity feed, THE CalFit_System SHALL show how each entry contributes to daily goal
4. WHEN exporting data, THE CalFit_System SHALL include goal and streak information in export files
5. WHEN syncing across devices, THE CalFit_System SHALL maintain consistent goal and streak data