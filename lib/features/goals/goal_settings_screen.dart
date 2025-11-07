import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:calfit/core/app_colors.dart';
import 'package:calfit/widgets/static_background.dart';
import 'package:calfit/data/models/daily_calorie_goal.dart';
import 'package:calfit/data/models/models.dart' hide ActivityLevel;
import 'package:calfit/data/repo/profile_repo.dart';
import 'package:calfit/services/goal_calculation_service.dart';
import 'package:calfit/services/auth_service.dart';
import 'package:calfit/widgets/goal_progress_widget.dart';
import 'package:calfit/services/streak_tracking_service.dart';
import 'package:calfit/services/profile_service.dart';
import 'package:calfit/features/log/home_controller.dart';
import 'package:calfit/services/food_entry_service.dart';

class GoalSettingsScreen extends ConsumerStatefulWidget {
  const GoalSettingsScreen({super.key});

  @override
  ConsumerState<GoalSettingsScreen> createState() => _GoalSettingsScreenState();
}

class _GoalSettingsScreenState extends ConsumerState<GoalSettingsScreen> {
  final _calorieController = TextEditingController();
  ActivityLevel _selectedActivityLevel = ActivityLevel.moderatelyActive;
  WeightGoal _selectedWeightGoal = WeightGoal.maintain;
  bool _useRecommended = true;
  bool _isLoading = false;
  double? _recommendedCalories;

  @override
  void initState() {
    super.initState();
    _loadCurrentGoal();
    _calculateRecommendation();
  }

  @override
  void dispose() {
    _calorieController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentGoal() async {
    try {
      final authService = ref.read(authServiceProvider);
      final userId = await authService.getCurrentUserId();
      if (userId == null) return;

      // First try to load from the local goal system
      final goal = await ref.read(currentGoalProvider(userId).future);
      if (goal != null) {
        setState(() {
          _calorieController.text = goal.calorieTarget.toInt().toString();
          _selectedActivityLevel = goal.activityLevel ?? ActivityLevel.moderatelyActive;
          _selectedWeightGoal = goal.weightGoal ?? WeightGoal.maintain;
          _useRecommended = goal.source == GoalSource.bmrCalculated;
        });
        return;
      }

      // If no local goal exists, try to load from user profile
      final profileService = ref.read(profileServiceProvider);
      final userProfile = await profileService.getProfile();
      final dailyCalorieGoal = userProfile?['dailyCalorieGoal'] as int?;
      
      if (dailyCalorieGoal != null) {
        setState(() {
          _calorieController.text = dailyCalorieGoal.toString();
          _useRecommended = false; // Assume it's a custom goal if it's in the profile
        });
      }
    } catch (e) {
      // Handle error silently
      print('Error loading current goal: $e');
    }
  }

  Future<void> _calculateRecommendation() async {
    try {
      final authService = ref.read(authServiceProvider);
      final userId = await authService.getCurrentUserId();
      if (userId == null) return;

      final profile = await ref.read(profileRepositoryProvider).getProfile();
      if (profile == null) return;

      final service = ref.read(goalCalculationServiceProvider);
      final recommendedGoal = await service.generateRecommendedGoal(
        userId: userId,
        profile: profile,
        activityLevel: _selectedActivityLevel,
        weightGoal: _selectedWeightGoal,
      );

      setState(() {
        _recommendedCalories = recommendedGoal.calorieTarget;
        if (_useRecommended) {
          _calorieController.text = recommendedGoal.calorieTarget.toInt().toString();
        }
      });
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _saveGoal() async {
    if (_isLoading) return;

    final calorieText = _calorieController.text.trim();
    if (calorieText.isEmpty) {
      _showError('Please enter a calorie goal');
      return;
    }

    final calories = double.tryParse(calorieText);
    if (calories == null || calories < 1000 || calories > 5000) {
      _showError('Please enter a valid calorie goal between 1000 and 5000');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = ref.read(authServiceProvider);
      final userId = await authService.getCurrentUserId();
      if (userId == null) throw Exception('User not logged in');

      final service = ref.read(goalCalculationServiceProvider);

      if (_useRecommended) {
        // Generate recommended goal with current settings
        final profile = await ref.read(profileRepositoryProvider).getProfile();
        if (profile != null) {
          final recommendedGoal = await service.generateRecommendedGoal(
            userId: userId,
            profile: profile,
            activityLevel: _selectedActivityLevel,
            weightGoal: _selectedWeightGoal,
          );
          await service.updateGoalForUser(userId, recommendedGoal);
        }
      } else {
        // Set manual goal
        await service.setManualGoal(
          userId: userId,
          calorieTarget: calories,
        );
        print('DEBUG: Manual goal saved: $calories for user: $userId');
      }

      // IMPORTANT: Also update the user's profile in the backend
      // This ensures the home screen can read the daily calorie goal
      await _updateUserProfileGoal(calories.toInt());

      // Wait a moment for database operation to complete
      await Future.delayed(const Duration(milliseconds: 200));
      
      // Invalidate all related providers to force refresh
      ref.invalidate(currentGoalProvider);
      ref.invalidate(goalProgressProvider);
      ref.invalidate(goalForDateProvider);
      ref.invalidate(streakSummaryProvider);
      
      // Also invalidate the home controller to refresh the home screen
      ref.invalidate(homeControllerProvider);
      
      // Update streak tracking for goal change
      await _updateStreakForGoalChange(calories.toInt());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Goal saved successfully!'),
            backgroundColor: AppColors.accent,
          ),
        );
        context.go('/');
      }
    } catch (e) {
      _showError('Failed to save goal: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateUserProfileGoal(int calorieGoal) async {
    try {
      // Import and use the profile service to update the user's daily calorie goal
      final profileService = ref.read(profileServiceProvider);
      await profileService.updateProfile(dailyCalorieGoal: calorieGoal);
      print('✅ User profile updated with daily calorie goal: $calorieGoal');
    } catch (e) {
      print('❌ Failed to update user profile goal: $e');
      // Don't throw error here as the local goal was saved successfully
    }
  }

  Future<void> _updateStreakForGoalChange(int newCalorieGoal) async {
    try {
      final authService = ref.read(authServiceProvider);
      final userId = await authService.getCurrentUserId();
      if (userId == null) return;

      // Update streak for today with the new goal
      final today = DateTime.now();
      final dateStr = today.toIso8601String().split('T')[0];
      
      // Get today's food entries to calculate current calories
      final foodEntryService = ref.read(foodEntryServiceProvider);
      final totals = await foodEntryService.getDailyTotals(dateStr);
      final totalCalories = totals['calories'] ?? 0.0;

      // Update streak tracking with the new goal
      final streakService = ref.read(streakTrackingServiceProvider);
      final result = await streakService.updateStreakForFoodEntry(
        userId: userId,
        date: today,
        totalCalories: totalCalories,
        dailyGoal: newCalorieGoal.toDouble(),
      );

      print('🔥 Streak updated for goal change: ${result.record.goalAchieved ? "Goal achieved" : "Goal missed"}');
      if (result.streakReset) {
        print('💥 Streak reset due to goal change: ${result.resetReason}');
      }
    } catch (e) {
      print('❌ Failed to update streak for goal change: $e');
      // Don't throw error - streak tracking shouldn't break goal saving
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StaticBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.getBorder(context),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: IconButton(
                        onPressed: () => context.go('/'),
                        icon: Icon(
                          Icons.arrow_back,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Daily Goal Settings',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Goal Type Selection
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.getCardBackground(context),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.getBorder(context),
                            width: 1,
                          ),
                          boxShadow: AppColors.getCardShadow(context),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Goal Type',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.getTextPrimary(context),
                              ),
                            ),
                            const SizedBox(height: 16),
                            
                            // Recommended Goal Option
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _useRecommended = true;
                                  if (_recommendedCalories != null) {
                                    _calorieController.text = _recommendedCalories!.toInt().toString();
                                  }
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: _useRecommended 
                                      ? AppColors.accent.withOpacity(0.1)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _useRecommended 
                                        ? AppColors.accent
                                        : AppColors.getBorder(context),
                                    width: _useRecommended ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _useRecommended ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                                      color: _useRecommended ? AppColors.accent : AppColors.getTextSecondary(context),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Recommended Goal',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.getTextPrimary(context),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Based on your profile and activity level',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppColors.getTextSecondary(context),
                                            ),
                                          ),
                                          if (_recommendedCalories != null) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              '${_recommendedCalories!.toInt()} calories/day',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.accent,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 12),
                            
                            // Manual Goal Option
                            GestureDetector(
                              onTap: () {
                                setState(() => _useRecommended = false);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: !_useRecommended 
                                      ? AppColors.accent.withOpacity(0.1)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: !_useRecommended 
                                        ? AppColors.accent
                                        : AppColors.getBorder(context),
                                    width: !_useRecommended ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      !_useRecommended ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                                      color: !_useRecommended ? AppColors.accent : AppColors.getTextSecondary(context),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Custom Goal',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.getTextPrimary(context),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Set your own daily calorie target',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppColors.getTextSecondary(context),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Calorie Goal Input
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.getCardBackground(context),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.getBorder(context),
                            width: 1,
                          ),
                          boxShadow: AppColors.getCardShadow(context),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily Calorie Goal',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.getTextPrimary(context),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _calorieController,
                              keyboardType: TextInputType.number,
                              enabled: !_useRecommended,
                              style: TextStyle(
                                color: AppColors.getTextPrimary(context),
                                fontSize: 16,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Calories per day',
                                labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                                suffixText: 'cal',
                                suffixStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: AppColors.getBorder(context)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: AppColors.getBorder(context)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppColors.accent, width: 2),
                                ),
                                disabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: AppColors.getBorder(context).withOpacity(0.5)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (_useRecommended) ...[
                        const SizedBox(height: 20),

                        // Activity Level Selection
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.getCardBackground(context),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.getBorder(context),
                              width: 1,
                            ),
                            boxShadow: AppColors.getCardShadow(context),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Activity Level',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.getTextPrimary(context),
                                ),
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<ActivityLevel>(
                                value: _selectedActivityLevel,
                                dropdownColor: AppColors.getCardBackground(context),
                                items: ActivityLevel.values.map((level) {
                                  return DropdownMenuItem(
                                    value: level,
                                    child: Text(
                                      level.label,
                                      style: TextStyle(color: AppColors.getTextPrimary(context)),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _selectedActivityLevel = value);
                                    _calculateRecommendation();
                                  }
                                },
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: AppColors.getBorder(context)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: AppColors.getBorder(context)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: AppColors.accent, width: 2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Weight Goal Selection
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.getCardBackground(context),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.getBorder(context),
                              width: 1,
                            ),
                            boxShadow: AppColors.getCardShadow(context),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Weight Goal',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.getTextPrimary(context),
                                ),
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<WeightGoal>(
                                value: _selectedWeightGoal,
                                dropdownColor: AppColors.getCardBackground(context),
                                items: WeightGoal.values.map((goal) {
                                  return DropdownMenuItem(
                                    value: goal,
                                    child: Text(
                                      goal.label,
                                      style: TextStyle(color: AppColors.getTextPrimary(context)),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _selectedWeightGoal = value);
                                    _calculateRecommendation();
                                  }
                                },
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: AppColors.getBorder(context)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: AppColors.getBorder(context)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: AppColors.accent, width: 2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 30),

                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: FilledButton(
                          onPressed: _isLoading ? null : _saveGoal,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  'Save Goal',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}