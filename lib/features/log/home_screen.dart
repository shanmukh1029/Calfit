import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:calfit/widgets/static_background.dart';
import 'package:calfit/widgets/weekly_calendar_widget.dart';
import 'package:calfit/widgets/macro_circle_widget.dart';
import 'package:calfit/widgets/activity_feed_widget.dart';
import 'package:calfit/widgets/goal_progress_widget.dart';
import 'package:calfit/widgets/streak_counter_widget.dart';
import 'package:calfit/widgets/glass_nav_bar.dart';
import 'package:calfit/data/repo/profile_repo.dart';
import 'package:calfit/core/app_colors.dart';
import 'package:calfit/features/log/home_controller.dart';
import 'package:calfit/services/profile_service.dart';

final _currentUserProfileProvider = FutureProvider((ref) async {
  return await ref.read(profileRepositoryProvider).getProfile();
});

class HomeScreenView extends ConsumerStatefulWidget {
  const HomeScreenView({super.key});

  @override
  ConsumerState<HomeScreenView> createState() => _HomeScreenViewState();
}

class _HomeScreenViewState extends ConsumerState<HomeScreenView> with WidgetsBindingObserver {
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh data when app comes back to foreground
      ref.read(homeControllerProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(homeControllerProvider);
    final asyncProfile = ref.watch(_currentUserProfileProvider);
    
    return Scaffold(
      body: StaticBackground(
        child: SafeArea(
          child: asyncState.when(
            loading: () => const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppColors.accent),
                  SizedBox(height: 16),
                  Text('Loading CalFit...', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, color: Colors.red, size: 48),
                  SizedBox(height: 16),
                  Text(
                    'Error: $error',
                    style: TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref.refresh(homeControllerProvider),
                    child: Text('Retry'),
                  ),
                ],
              ),
            ),
            data: (state) => RefreshIndicator(
              onRefresh: () async {
                await ref.read(homeControllerProvider.notifier).refresh();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
              children: [
                // Profile completion banner (if needed)
                _buildProfileBanner(context),
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CalFit',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.getTextPrimary(context),
                              ),
                            ),
                            Text(
                              'Track your nutrition goals',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.getTextSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: AppColors.getButtonShadow(context),
                        ),
                        child: IconButton(
                          onPressed: () {
                            // Navigate to add food screen
                            context.go('/add-food');
                          },
                          icon: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Weekly Calendar
                WeeklyCalendarWidget(
                  selectedDate: state.selectedDate,
                  onDateSelected: (date) {
                    ref.read(homeControllerProvider.notifier).selectDate(date);
                  },
                  daysWithData: state.daysWithData.entries
                      .where((entry) => entry.value)
                      .map((entry) => DateTime.parse(entry.key))
                      .toSet(),
                ),
                
                const SizedBox(height: 20),
                
                // Main content
                Column(
                      children: [
                        // Two equal square cards side by side
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              // Streak Counter Card
                              Expanded(
                                child: AspectRatio(
                                  aspectRatio: 1.0, // Square aspect ratio
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: AppColors.getCardShadow(context),
                                    ),
                                    child: const StreakCounterWidget(
                                      showMilestones: false,
                                      isCompact: true,
                                    ),
                                  ),
                                ),
                              ),
                              
                              const SizedBox(width: 16),
                              
                              // Goal Progress Card
                              Expanded(
                                child: AspectRatio(
                                  aspectRatio: 1.0, // Square aspect ratio
                                  child: GestureDetector(
                                    onTap: () {
                                      // Navigate to goals screen
                                      context.go('/goals');
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.getSurface(context),
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: AppColors.getCardShadow(context),
                                      ),
                                      child: _buildGoalCard(context, state),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Daily Goal Progress Circle
                        _buildDailyGoalWidget(context, state),
                        
                        const SizedBox(height: 30),
                        
                        // Macro circles
                        MacroCirclesRow(
                          protein: state.proteinTotal,
                          carbs: state.carbsTotal,
                          fat: state.fatTotal,
                          proteinGoal: state.macroGoals?.proteinGoalG ?? 150,
                          carbsGoal: state.macroGoals?.carbsGoalG ?? 200,
                          fatGoal: state.macroGoals?.fatGoalG ?? 65,
                          onMacroTap: (macroType) {
                            // Show macro details dialog
                            _showMacroDetailsDialog(context, macroType, state);
                          },
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Activity Feed
                        ActivityFeedWidget(
                          entries: state.entries,
                          onEntryTap: (entry) {
                            _showEntryDetailsDialog(context, entry);
                          },
                        ),
                        
                        const SizedBox(height: 20),
                      ],
                    ),
                  ],
                ), // Closes Column for data: (state)
              ), // Closes SingleChildScrollView
            ), // Closes RefreshIndicator
        ), // Closes asyncState.when()
      ), // Closes SafeArea
    ), // Closes StaticBackground
      bottomNavigationBar: const GlassNavBar(currentIndex: 0),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF00D4FF),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  void _showMacroDetailsDialog(BuildContext context, dynamic macroType, dynamic state) {
    final macroName = macroType.toString().split('.').last;
    
    // Get macro values from state (you may need to adjust based on your state structure)
    double currentValue = 0;
    double goalValue = 0;
    String unit = 'g';
    
    // Set values based on macro type
    switch (macroName.toLowerCase()) {
      case 'protein':
        currentValue = state.analytics?.proteinTotal ?? 0;
        goalValue = 150; // Default or get from user goals
        unit = 'g';
        break;
      case 'carbs':
        currentValue = state.analytics?.carbsTotal ?? 0;
        goalValue = 200; // Default or get from user goals
        unit = 'g';
        break;
      case 'fat':
        currentValue = state.analytics?.fatTotal ?? 0;
        goalValue = 65; // Default or get from user goals
        unit = 'g';
        break;
    }
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.getSurface(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            '$macroName Details',
            style: TextStyle(
              color: AppColors.getTextPrimary(context),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Current:',
                    style: TextStyle(
                      color: AppColors.getTextSecondary(context),
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${currentValue.toStringAsFixed(1)}$unit',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Goal:',
                    style: TextStyle(
                      color: AppColors.getTextSecondary(context),
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${goalValue.toStringAsFixed(1)}$unit',
                    style: TextStyle(
                      color: AppColors.getTextPrimary(context),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Remaining:',
                    style: TextStyle(
                      color: AppColors.getTextSecondary(context),
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${(goalValue - currentValue).toStringAsFixed(1)}$unit',
                    style: TextStyle(
                      color: (goalValue - currentValue) > 0 
                        ? AppColors.getTextPrimary(context)
                        : Colors.red,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.accent,
              ),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDailyGoalWidget(BuildContext context, dynamic state) {
    final currentCalories = state.caloriesTotal.toInt();
    final dailyGoal = state.dailyCalorieGoal ?? 2000; // Default to 2000 if not set
    final remaining = dailyGoal - currentCalories;
    final progress = (currentCalories / dailyGoal).clamp(0.0, 1.0);
    
    // Determine colors based on progress
    Color progressColor;
    Color textColor = AppColors.getTextPrimary(context);
    
    if (progress >= 1.0) {
      // Goal achieved or exceeded
      progressColor = Colors.green;
    } else if (progress >= 0.8) {
      // Close to goal
      progressColor = AppColors.accent;
    } else {
      // Still working toward goal
      progressColor = AppColors.accent.withOpacity(0.7);
    }

    return GestureDetector(
      onTap: () {
        _showDailyGoalDetailsDialog(context, currentCalories, dailyGoal, remaining);
      },
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.getSurface(context),
          boxShadow: AppColors.getCardShadow(context),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background circle
            SizedBox(
              width: 180,
              height: 180,
              child: CircularProgressIndicator(
                value: 1.0,
                strokeWidth: 8,
                backgroundColor: AppColors.getTextSecondary(context).withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.getTextSecondary(context).withOpacity(0.1),
                ),
              ),
            ),
            // Progress circle
            SizedBox(
              width: 180,
              height: 180,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 8,
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                strokeCap: StrokeCap.round,
              ),
            ),
            // Center content
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$currentCalories',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                Text(
                  'of $dailyGoal',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'calories',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: remaining > 0 
                        ? progressColor.withOpacity(0.1)
                        : Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    remaining > 0 
                        ? '$remaining left'
                        : progress >= 1.0 
                            ? 'Goal achieved!'
                            : 'Over by ${remaining.abs()}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: remaining > 0 
                          ? progressColor
                          : progress >= 1.0 
                              ? Colors.green
                              : Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
            // Achievement indicator
            if (progress >= 1.0)
              Positioned(
                top: 20,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showDailyGoalDetailsDialog(BuildContext context, int currentCalories, int dailyGoal, int remaining) {
    final progress = (currentCalories / dailyGoal * 100).toInt();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.getSurface(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.local_fire_department,
                color: AppColors.accent,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Daily Goal Progress',
                style: TextStyle(
                  color: AppColors.getTextPrimary(context),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Current:',
                    style: TextStyle(
                      color: AppColors.getTextSecondary(context),
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '$currentCalories kcal',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Daily Goal:',
                    style: TextStyle(
                      color: AppColors.getTextSecondary(context),
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '$dailyGoal kcal',
                    style: TextStyle(
                      color: AppColors.getTextPrimary(context),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    remaining > 0 ? 'Remaining:' : 'Over by:',
                    style: TextStyle(
                      color: AppColors.getTextSecondary(context),
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${remaining.abs()} kcal',
                    style: TextStyle(
                      color: remaining > 0 
                        ? AppColors.getTextPrimary(context)
                        : Colors.orange,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress:',
                    style: TextStyle(
                      color: AppColors.getTextSecondary(context),
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '$progress%',
                    style: TextStyle(
                      color: progress >= 100 
                        ? Colors.green
                        : AppColors.accent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (progress >= 100) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.celebration,
                        color: Colors.green,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Congratulations! You\'ve reached your daily calorie goal!',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.accent,
              ),
              child: const Text('Close'),
            ),
            if (remaining > 0)
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go('/add-food');
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Add Food'),
              ),
          ],
        );
      },
    );
  }

  Widget _buildGoalCard(BuildContext context, dynamic state) {
    final dailyGoal = state.dailyCalorieGoal;
    
    if (dailyGoal == null) {
      // Show "No Goal Set" state
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.flag_outlined,
              size: 32,
              color: AppColors.getTextSecondary(context),
            ),
            const SizedBox(height: 8),
            Text(
              'No Goal Set',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.getTextPrimary(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Set a daily calorie goal to track your progress',
              style: TextStyle(
                fontSize: 10,
                color: AppColors.getTextSecondary(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    
    // Show goal progress
    final currentCalories = state.caloriesTotal.toInt();
    final progress = (currentCalories / dailyGoal).clamp(0.0, 1.0);
    
    Color progressColor;
    if (progress >= 1.0) {
      progressColor = Colors.green;
    } else if (progress >= 0.8) {
      progressColor = AppColors.accent;
    } else {
      progressColor = AppColors.accent.withOpacity(0.7);
    }
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            progress >= 1.0 ? Icons.check_circle : Icons.track_changes,
            color: progressColor,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            '$currentCalories',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.getTextPrimary(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'of $dailyGoal cal',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.getTextSecondary(context),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.getTextSecondary(context).withOpacity(0.2),
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: Container(
                decoration: BoxDecoration(
                  color: progressColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEntryDetailsDialog(BuildContext context, dynamic entry) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.getSurface(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getMealTypeColor(entry.mealType).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getMealTypeIcon(entry.mealType),
                  color: _getMealTypeColor(entry.mealType),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name,
                      style: TextStyle(
                        color: AppColors.getTextPrimary(context),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (entry.brand != null)
                      Text(
                        entry.brand!,
                        style: TextStyle(
                          color: AppColors.getTextSecondary(context),
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Meal type and time
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getMealTypeColor(entry.mealType).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getMealTypeIcon(entry.mealType),
                      color: _getMealTypeColor(entry.mealType),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _getMealTypeLabel(entry.mealType),
                      style: TextStyle(
                        color: _getMealTypeColor(entry.mealType),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _formatTime(entry.timestamp),
                      style: TextStyle(
                        color: AppColors.getTextSecondary(context),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Quantity info
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Quantity:',
                    style: TextStyle(
                      color: AppColors.getTextSecondary(context),
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${entry.qty}x${entry.grams != null && entry.grams! > 0 ? ' (${entry.grams!.toInt()}g)' : ''}',
                    style: TextStyle(
                      color: AppColors.getTextPrimary(context),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Nutrition information
              Text(
                'Nutrition Information',
                style: TextStyle(
                  color: AppColors.getTextPrimary(context),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              
              _buildNutritionRow(context, 'Calories', '${entry.caloriesTotal.toInt()}', 'kcal', Colors.orange),
              if (entry.proteinG != null && entry.proteinG! > 0)
                _buildNutritionRow(context, 'Protein', '${entry.proteinG!.toStringAsFixed(1)}', 'g', Colors.blue),
              if (entry.carbsG != null && entry.carbsG! > 0)
                _buildNutritionRow(context, 'Carbs', '${entry.carbsG!.toStringAsFixed(1)}', 'g', Colors.green),
              if (entry.fatG != null && entry.fatG! > 0)
                _buildNutritionRow(context, 'Fat', '${entry.fatG!.toStringAsFixed(1)}', 'g', Colors.purple),
              if (entry.fiberG != null && entry.fiberG! > 0)
                _buildNutritionRow(context, 'Fiber', '${entry.fiberG!.toStringAsFixed(1)}', 'g', Colors.brown),
              if (entry.sugarG != null && entry.sugarG! > 0)
                _buildNutritionRow(context, 'Sugar', '${entry.sugarG!.toStringAsFixed(1)}', 'g', Colors.pink),
              if (entry.sodiumMg != null && entry.sodiumMg! > 0)
                _buildNutritionRow(context, 'Sodium', '${entry.sodiumMg!.toStringAsFixed(0)}', 'mg', Colors.red),
              
              if (entry.notes != null && entry.notes!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Notes',
                  style: TextStyle(
                    color: AppColors.getTextPrimary(context),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.getTextSecondary(context).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    entry.notes!,
                    style: TextStyle(
                      color: AppColors.getTextPrimary(context),
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.getTextSecondary(context),
              ),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                // TODO: Navigate to edit entry screen
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.black,
              ),
              child: const Text('Edit'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNutritionRow(BuildContext context, String label, String value, String unit, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: AppColors.getTextSecondary(context),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          Text(
            '$value $unit',
            style: TextStyle(
              color: AppColors.getTextPrimary(context),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods for meal types (moved from activity feed widget)
  IconData _getMealTypeIcon(dynamic mealType) {
    switch (mealType.toString().split('.').last) {
      case 'breakfast':
        return Icons.wb_sunny;
      case 'lunch':
        return Icons.wb_sunny_outlined;
      case 'dinner':
        return Icons.nights_stay;
      case 'snack':
        return Icons.cookie;
      default:
        return Icons.fastfood;
    }
  }

  Color _getMealTypeColor(dynamic mealType) {
    switch (mealType.toString().split('.').last) {
      case 'breakfast':
        return Colors.orange;
      case 'lunch':
        return Colors.green;
      case 'dinner':
        return Colors.purple;
      case 'snack':
        return Colors.blue;
      default:
        return AppColors.accent;
    }
  }

  String _getMealTypeLabel(dynamic mealType) {
    switch (mealType.toString().split('.').last) {
      case 'breakfast':
        return 'Breakfast';
      case 'lunch':
        return 'Lunch';
      case 'dinner':
        return 'Dinner';
      case 'snack':
        return 'Snack';
      default:
        return 'Meal';
    }
  }

  String _formatTime(int timestamp) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final entryDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    if (entryDate == today) {
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (entryDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else {
      return '${dateTime.month}/${dateTime.day} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }

  Widget _buildProfileBanner(BuildContext context) {
    return FutureBuilder<bool>(
      future: ref.read(profileServiceProvider).isProfileComplete(),
      builder: (context, snapshot) {
        // Only show banner if profile is incomplete
        if (snapshot.hasData && !snapshot.data!) {
          return Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.accent, Color(0xFFFFE082)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.person_outline,
                  color: Colors.black,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Complete Your Profile',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Get personalized calorie goals and better recommendations',
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    context.go('/profile-completion');
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.black.withOpacity(0.1),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Complete',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: () {
                    // Dismiss banner - trigger rebuild to hide it
                    setState(() {});
                  },
                  icon: const Icon(
                    Icons.close,
                    color: Colors.black54,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 24,
                    minHeight: 24,
                  ),
                ),
              ],
            ),
          );
        }
        // Return empty container if profile is complete or loading
        return const SizedBox.shrink();
      },
    );
  }

}