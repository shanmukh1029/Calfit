import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import 'package:calfit/core/app_colors.dart';
import 'package:calfit/services/goal_calculation_service.dart';
import 'package:calfit/services/auth_service.dart';
import 'package:calfit/data/repo/analytics_repo.dart';

class GoalProgress {
  final double caloriesConsumed;
  final double calorieTarget;
  final double progressPercentage;
  final bool isOverTarget;
  final double overageAmount;
  final bool goalAchieved;
  final double remainingCalories;

  GoalProgress({
    required this.caloriesConsumed,
    required this.calorieTarget,
  }) : progressPercentage = calorieTarget > 0 ? caloriesConsumed / calorieTarget : 0.0,
       isOverTarget = caloriesConsumed > calorieTarget,
       overageAmount = math.max(0, caloriesConsumed - calorieTarget),
       goalAchieved = (caloriesConsumed - calorieTarget).abs() <= 50,
       remainingCalories = math.max(0, calorieTarget - caloriesConsumed);
}

// Provider for goal progress
final goalProgressProvider = FutureProvider.family<GoalProgress?, DateTime>((ref, date) async {
  try {
    final authService = ref.read(authServiceProvider);
    final userId = await authService.getCurrentUserId();
    if (userId == null) {
      print('DEBUG: No userId found in goalProgressProvider');
      return null;
    }

    // Get goal for the date
    final goal = await ref.read(goalForDateProvider((userId: userId, date: date)).future);
    print('DEBUG: Goal found for ${date.toIso8601String().split('T')[0]}: ${goal?.calorieTarget ?? 'null'}');
    if (goal == null) return null;

    // Get calories consumed for the date
    final analyticsRepo = ref.read(analyticsRepositoryProvider);
    final dateStr = date.toIso8601String().split('T')[0];
    final dayTotals = await analyticsRepo.getCached(dateStr);
    
    final caloriesConsumed = dayTotals?.caloriesTotal ?? 0.0;

    return GoalProgress(
      caloriesConsumed: caloriesConsumed,
      calorieTarget: goal.calorieTarget,
    );
  } catch (e) {
    return null;
  }
});

class GoalProgressWidget extends ConsumerWidget {
  final DateTime date;
  final bool showDetails;
  final bool compact;
  final bool isCompact;

  const GoalProgressWidget({
    super.key,
    required this.date,
    this.showDetails = true,
    this.compact = false,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalProgress = ref.watch(goalProgressProvider(date));

    return goalProgress.when(
      data: (progress) => progress != null 
          ? _buildProgressBar(context, progress)
          : _buildNoGoalState(context),
      loading: () => _buildLoadingState(context),
      error: (error, stack) => _buildErrorState(context),
    );
  }

  Widget _buildProgressBar(BuildContext context, GoalProgress progress) {
    if (compact || isCompact) {
      return _buildCompactProgress(context, progress);
    }

    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Goal Progress',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.getTextPrimary(context),
                ),
              ),
              if (progress.goalAchieved)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 16,
                        color: AppColors.accent,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Goal Met!',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Progress bar
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.getBorder(context),
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: math.min(1.0, progress.progressPercentage),
              child: Container(
                decoration: BoxDecoration(
                  color: _getProgressColor(progress.progressPercentage),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Progress details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${progress.caloriesConsumed.toInt()} cal',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.getTextPrimary(context),
                ),
              ),
              Text(
                'Goal: ${progress.calorieTarget.toInt()} cal',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.getTextSecondary(context),
                ),
              ),
            ],
          ),
          
          if (showDetails) ...[
            const SizedBox(height: 8),
            if (progress.isOverTarget)
              Text(
                '+${progress.overageAmount.toInt()} cal over goal',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              )
            else
              Text(
                '${progress.remainingCalories.toInt()} cal remaining',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.getTextMuted(context),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompactProgress(BuildContext context, GoalProgress progress) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            progress.goalAchieved ? Icons.check_circle : Icons.track_changes,
            color: _getProgressColor(progress.progressPercentage),
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            '${progress.caloriesConsumed.toInt()}',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.getTextPrimary(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'of ${progress.calorieTarget.toInt()} cal',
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
              color: AppColors.getBorder(context),
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: math.min(1.0, progress.progressPercentage),
              child: Container(
                decoration: BoxDecoration(
                  color: _getProgressColor(progress.progressPercentage),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoGoalState(BuildContext context) {
    if (isCompact) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.flag_outlined,
              size: 32,
              color: AppColors.getTextMuted(context),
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.getCardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.getBorder(context),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.flag_outlined,
            size: 32,
            color: AppColors.getTextMuted(context),
          ),
          const SizedBox(height: 8),
          Text(
            'No Goal Set',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.getTextPrimary(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Set a daily calorie goal to track your progress',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.getTextSecondary(context),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.getCardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.getBorder(context),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.getBorder(context),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 60,
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.getBorder(context),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Container(
                width: 80,
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.getBorder(context),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.getCardBackground(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.red.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            size: 32,
            color: Colors.red,
          ),
          const SizedBox(height: 8),
          Text(
            'Unable to load goal progress',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.getTextPrimary(context),
            ),
          ),
        ],
      ),
    );
  }

  Color _getProgressColor(double percentage) {
    if (percentage >= 0.9 && percentage <= 1.1) {
      return AppColors.accent; // Green for achieved
    } else if (percentage > 1.1) {
      return Colors.orange; // Orange for over target
    } else if (percentage >= 0.7) {
      return Colors.blue; // Blue for good progress
    } else {
      return Colors.grey; // Grey for low progress
    }
  }
}