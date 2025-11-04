# CalFit Streak and Goals - Implementation Plan

## Phase 1: Core Goal System and Database

- [ ] 1. Set up goal tracking database schema
  - [ ] 1.1 Create database migration script for goal tracking tables
    - Add daily_calorie_goals table with user goals by date
    - Add streak_records table for tracking daily achievements
    - Add user_streak_preferences table for user settings
    - Add achievements table for milestone tracking
    - _Requirements: 1.3, 3.1, 5.1_

  - [ ] 1.2 Create goal and streak data models
    - Implement DailyCalorieGoal model with goal source tracking
    - Create StreakRecord model with achievement status
    - Add StreakSummary model for current streak information
    - Create Achievement model for milestone celebrations
    - _Requirements: 1.1, 3.1, 4.2_

  - [ ] 1.3 Implement goal and streak DAOs
    - Create DailyCalorieGoalDao for goal database operations
    - Create StreakRecordDao for streak tracking operations
    - Create AchievementDao for milestone storage
    - Add UserStreakPreferencesDao for user settings
    - _Requirements: 1.3, 3.1, 4.5_

## Phase 2: Goal Calculation and BMR System

- [ ] 2. Implement goal calculation service
  - [ ] 2.1 Create BMR calculation engine
    - Implement Mifflin-St Jeor equation for BMR calculation
    - Add TDEE calculation with activity level multipliers
    - Create weight goal adjustments for calorie targets
    - Add validation for reasonable goal ranges (1000-5000 calories)
    - _Requirements: 6.1, 6.4, 9.1_

  - [ ] 2.2 Build goal calculation service
    - Create GoalCalculationService with BMR integration
    - Add automatic goal recommendation based on user profile
    - Implement goal storage and retrieval by date
    - Add goal update functionality with historical preservation
    - _Requirements: 1.1, 1.4, 6.1, 6.2_

  - [ ] 2.3 Create goal repository layer
    - Implement GoalRepository for business logic
    - Add goal caching for performance optimization
    - Create goal validation and error handling
    - Add goal history management
    - _Requirements: 1.3, 1.4, 9.2_

## Phase 3: Goal Progress Tracking and Visualization

- [ ] 3. Build goal progress tracking system
  - [ ] 3.1 Create goal progress calculation logic
    - Implement real-time calorie progress calculation
    - Add goal achievement determination with tolerance
    - Create progress percentage and overage calculations
    - Add integration with existing daily entry system
    - _Requirements: 2.1, 2.2, 2.3, 2.4_

  - [ ] 3.2 Build goal progress widget
    - Create GoalProgressWidget with animated progress bar
    - Add color coding for goal achievement status
    - Implement overage display for exceeded goals
    - Add tap-to-expand detailed progress view
    - _Requirements: 2.1, 2.3, 2.4_

  - [ ] 3.3 Integrate progress tracking with home screen
    - Add goal progress display to existing home dashboard
    - Update progress in real-time when food entries change
    - Create smooth animations for progress updates
    - Add goal vs actual calorie comparison display
    - _Requirements: 2.2, 2.5, 10.1_

## Phase 4: Streak Tracking System

- [ ] 4. Implement streak tracking logic
  - [ ] 4.1 Create streak tracking service
    - Implement StreakTrackingService with daily achievement checking
    - Add streak calculation logic with goal tolerance
    - Create streak reset and increment functionality
    - Add longest streak and total achievement day tracking
    - _Requirements: 3.1, 3.2, 3.4, 3.5_

  - [ ] 4.2 Build streak counter widget
    - Create StreakCounterWidget with fire icon and animations
    - Add current streak display with motivational styling
    - Implement milestone indicator integration
    - Add streak statistics display (current, longest, total)
    - _Requirements: 4.1, 4.5_

  - [ ] 4.3 Add streak freeze functionality
    - Implement streak freeze logic with weekly limits
    - Add streak freeze usage tracking and availability checking
    - Create streak freeze UI controls and indicators
    - Add streak freeze notification and confirmation
    - _Requirements: 7.1, 7.2, 7.3, 7.4_

## Phase 5: Achievement and Milestone System

- [ ] 5. Create achievement engine
  - [ ] 5.1 Implement milestone detection logic
    - Create StreakMilestone enum with achievement thresholds
    - Add milestone checking when streaks are updated
    - Implement achievement badge creation and storage
    - Add duplicate achievement prevention
    - _Requirements: 4.2, 4.3_

  - [ ] 5.2 Build achievement notification system
    - Create achievement celebration UI with animations
    - Add milestone notification display with emoji and titles
    - Implement achievement history and badge collection
    - Add achievement sharing functionality
    - _Requirements: 4.2, 4.3, 8.3_

  - [ ] 5.3 Add advanced achievement types
    - Create perfect week achievements for 7-day streaks
    - Add comeback achievements for streak recovery
    - Implement consistency achievements for monthly patterns
    - Create seasonal and special event achievements
    - _Requirements: 4.2, 4.4_

## Phase 6: Goal Settings and Management

- [ ] 6. Build goal management interface
  - [ ] 6.1 Create goal settings screen
    - Add daily calorie goal input with validation
    - Create BMR calculation display with user profile integration
    - Implement activity level selection with multiplier display
    - Add weight goal selection with calorie adjustment preview
    - _Requirements: 1.1, 1.2, 6.1, 6.4_

  - [ ] 6.2 Add goal recommendation system
    - Create automatic goal calculation based on user profile
    - Add goal adjustment suggestions based on achievement patterns
    - Implement goal recommendation explanations and rationale
    - Add goal override options for user customization
    - _Requirements: 6.1, 6.2, 6.3_

  - [ ] 6.3 Implement goal flexibility features
    - Add temporary daily goal override functionality
    - Create weekly goal pattern support for different days
    - Implement goal change date application (current vs future)
    - Add vacation/illness streak reset options
    - _Requirements: 9.1, 9.2, 9.3, 9.4_

## Phase 7: Historical Views and Analytics

- [ ] 7. Create goal and streak history views
  - [ ] 7.1 Build achievement history calendar
    - Create calendar view with goal achievement indicators
    - Add success/failure visual markers for each date
    - Implement date tap functionality for detailed day view
    - Add weekly and monthly achievement percentage display
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_

  - [ ] 7.2 Add streak analytics and trends
    - Create streak trend charts and visualizations
    - Add achievement rate calculations and displays
    - Implement goal vs actual calorie trend analysis
    - Add streak pattern identification and insights
    - _Requirements: 5.5, 4.5_

  - [ ] 7.3 Create advanced analytics dashboard
    - Add weekly and monthly streak summaries
    - Create goal achievement consistency metrics
    - Implement personalized insights and recommendations
    - Add comparative analytics and benchmarking
    - _Requirements: 5.5, 6.3_

## Phase 8: Notification and Reminder System

- [ ] 8. Implement goal notification system
  - [ ] 8.1 Create notification service
    - Implement GoalNotificationService with local notifications
    - Add daily progress reminder scheduling
    - Create goal achievement celebration notifications
    - Add streak milestone notification delivery
    - _Requirements: 8.1, 8.2, 8.3, 8.4_

  - [ ] 8.2 Add smart reminder logic
    - Create late-day progress reminder system
    - Add streak risk notification for low progress
    - Implement weekly streak summary notifications
    - Add notification preference management
    - _Requirements: 8.1, 8.4, 8.5_

  - [ ] 8.3 Create advanced notification features
    - Add personalized motivation messages
    - Create adaptive notification timing based on usage patterns
    - Implement notification A/B testing for effectiveness
    - Add social sharing integration for achievements
    - _Requirements: 8.1, 8.5_

## Phase 9: Integration with Existing Features

- [ ] 9. Integrate with existing CalFit features
  - [ ] 9.1 Connect with macro tracking system
    - Add goal progress display to macro circle widgets
    - Update goal progress when macro entries are logged
    - Create unified nutrition and calorie goal dashboard
    - Add goal achievement status to activity feed entries
    - _Requirements: 10.1, 10.3_

  - [ ] 9.2 Integrate with enhanced camera features
    - Update goal progress when AI food recognition adds entries
    - Add goal contribution display for scanned food items
    - Create quick goal check after food logging
    - Add goal-aware portion size suggestions
    - _Requirements: 10.2, 10.3_

  - [ ] 9.3 Add data export and sync functionality
    - Include goal and streak data in export functionality
    - Add goal and achievement data to backup systems
    - Create cross-device goal and streak synchronization
    - Add goal data to analytics and reporting features
    - _Requirements: 10.4, 10.5_

## Phase 10: Polish and User Experience

- [ ] 10. Final polish and optimization
  - [ ] 10.1 Add animations and micro-interactions
    - Create smooth progress bar animations for goal updates
    - Add celebration animations for streak milestones
    - Implement haptic feedback for goal achievements
    - Add loading states and skeleton screens for goal data
    - _Requirements: 4.4, 8.2, 8.4_

  - [ ] 10.2 Optimize performance and caching
    - Implement efficient goal and streak data caching
    - Add background calculation for streak updates
    - Create optimized database queries for historical data
    - Add lazy loading for achievement and history views
    - _Requirements: 3.1, 5.1_

  - [ ] 10.3 Add advanced user experience features
    - Create onboarding flow for goal and streak features
    - Add contextual help and feature discovery
    - Implement user feedback collection for goal recommendations
    - Add accessibility improvements for all goal and streak UI
    - _Requirements: 1.1, 6.1_

  - [ ] 10.4 Comprehensive testing and validation
    - Create unit tests for goal calculation algorithms
    - Add integration tests for streak tracking logic
    - Implement user acceptance tests for goal setting workflow
    - Add performance tests for large historical datasets
    - _Requirements: All requirements validation_