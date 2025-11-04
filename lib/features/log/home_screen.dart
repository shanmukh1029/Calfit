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
              child: CircularProgressIndicator(color: AppColors.accent),
            ),
            error: (error, stack) => Center(
              child: Text(
                'Error: $error',
                style: TextStyle(color: AppColors.getTextPrimary(context)),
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
                            // Navigate to search/add food screen
                            context.go('/search');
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
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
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
                                      child: GoalProgressWidget(
                                        date: DateTime.now(),
                                        showDetails: false,
                                        isCompact: true,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Calorie circle
                        Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.getSurface(context),
                            border: Border.all(
                              color: AppColors.accent,
                              width: 4,
                            ),
                            boxShadow: AppColors.getCardShadow(context),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${state.caloriesTotal.toInt()}',
                                  style: TextStyle(
                                    fontSize: 42,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.getTextPrimary(context),
                                  ),
                                ),
                                Text(
                                  'calories',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.getTextSecondary(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        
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
                            // TODO: Show entry details
                          },
                        ),
                        
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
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


}