import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import 'package:calfit/core/app_colors.dart';
import 'package:calfit/data/models/streak_record.dart';
import 'package:calfit/services/streak_tracking_service.dart';
import 'package:calfit/services/calorie_analytics_service.dart';

enum TimePeriod { days7, days20, days30, days60 }

class StreakVisualizationWidget extends ConsumerStatefulWidget {
  const StreakVisualizationWidget({super.key});

  @override
  ConsumerState<StreakVisualizationWidget> createState() => _StreakVisualizationWidgetState();
}

class _StreakVisualizationWidgetState extends ConsumerState<StreakVisualizationWidget> {
  TimePeriod _selectedPeriod = TimePeriod.days7;

  int get _dayCount {
    switch (_selectedPeriod) {
      case TimePeriod.days7:
        return 7;
      case TimePeriod.days20:
        return 20;
      case TimePeriod.days30:
        return 30;
      case TimePeriod.days60:
        return 60;
    }
  }

  @override
  Widget build(BuildContext context) {
    final streakSummary = ref.watch(streakSummaryProvider);
    final calorieData = ref.watch(calorieDataProvider(_dayCount));
    final averageGoalPercentage = ref.watch(averageGoalPercentageProvider(_dayCount));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.getCardBackground(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.getCardShadow(context),
      ),
      child: Column(
        children: [
          // Streak Header with Fire Icon
          _buildStreakHeader(streakSummary),
          
          const SizedBox(height: 24),
          
          // Weekly Calendar View
          _buildWeeklyCalendar(),
          
          const SizedBox(height: 32),
          
          // Time Period Selector
          _buildTimePeriodSelector(),
          
          const SizedBox(height: 24),
          
          // Goal Progress Chart
          _buildGoalProgressChart(calorieData, averageGoalPercentage),
          
          const SizedBox(height: 20),
          
          // Motivational Message
          _buildMotivationalMessage(streakSummary),
        ],
      ),
    );
  }

  Widget _buildStreakHeader(AsyncValue<StreakSummary?> streakSummary) {
    return streakSummary.when(
      data: (summary) => Column(
        children: [
          // Fire Icon with Streak Number
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      Colors.orange.shade300,
                      Colors.orange.shade600,
                      Colors.orange.shade800,
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_fire_department,
                  size: 80,
                  color: Colors.white,
                ),
              ),
              Positioned(
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '${summary?.currentStreak ?? 0}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Text(
            'Day Streak',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.orange.shade700,
            ),
          ),
          
          // Sparkle decorations
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Icon(Icons.star, color: Colors.orange.shade300, size: 16),
              Icon(Icons.star, color: Colors.orange.shade400, size: 20),
              const SizedBox(width: 100), // Space for main content
              Icon(Icons.star, color: Colors.orange.shade400, size: 20),
              Icon(Icons.star, color: Colors.orange.shade300, size: 16),
            ],
          ),
        ],
      ),
      loading: () => const CircularProgressIndicator(),
      error: (error, stack) => const Icon(Icons.error),
    );
  }

  Widget _buildWeeklyCalendar() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    
    return Column(
      children: [
        // Day labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
              .map((day) => SizedBox(
                    width: 40,
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                  ))
              .toList(),
        ),
        
        const SizedBox(height: 12),
        
        // Day circles
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(7, (index) {
            final date = weekStart.add(Duration(days: index));
            final isToday = date.day == now.day && date.month == now.month;
            final isPast = date.isBefore(now);
            final isAchieved = isPast && (index < 2); // Mock data: first 2 days achieved
            
            return Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isAchieved 
                    ? Colors.orange.shade600
                    : isPast 
                        ? Colors.grey.shade300
                        : Colors.grey.shade200,
                shape: BoxShape.circle,
                border: isToday 
                    ? Border.all(color: AppColors.accent, width: 2)
                    : null,
              ),
              child: isAchieved
                  ? const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 20,
                    )
                  : null,
            );
          }),
        ),
      ],
    );
  }

  Widget _buildTimePeriodSelector() {
    return Row(
      children: [
        _buildPeriodButton('7 Days', TimePeriod.days7),
        const SizedBox(width: 8),
        _buildPeriodButton('20 Days', TimePeriod.days20),
        const SizedBox(width: 8),
        _buildPeriodButton('30 Days', TimePeriod.days30),
        const SizedBox(width: 8),
        _buildPeriodButton('60 Days', TimePeriod.days60),
      ],
    );
  }

  Widget _buildPeriodButton(String label, TimePeriod period) {
    final isSelected = _selectedPeriod == period;
    
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPeriod = period),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected 
                ? AppColors.accent.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected 
                  ? AppColors.accent
                  : AppColors.getBorder(context),
              width: 1,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected 
                  ? AppColors.accent
                  : AppColors.getTextSecondary(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGoalProgressChart(
    AsyncValue<List<CalorieDataPoint>> calorieData,
    AsyncValue<double> averageGoalPercentage,
  ) {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Calorie Intake Progress',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.getTextPrimary(context),
                ),
              ),
              averageGoalPercentage.when(
                data: (percentage) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.getBorder(context),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.flag,
                        size: 14,
                        color: AppColors.getTextSecondary(context),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${percentage.toInt()}% avg goal',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.getTextSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                loading: () => const SizedBox(width: 100, height: 20),
                error: (error, stack) => const SizedBox.shrink(),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Expanded(
            child: calorieData.when(
              data: (dataPoints) => dataPoints.isNotEmpty
                  ? _buildLineChart(dataPoints)
                  : _buildNoDataMessage(),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildErrorMessage(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart(List<CalorieDataPoint> dataPoints) {
    return CustomPaint(
      painter: CalorieLineChartPainter(dataPoints, context),
      size: const Size(double.infinity, double.infinity),
    );
  }

  Widget _buildNoDataMessage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart,
            size: 48,
            color: AppColors.getTextMuted(context),
          ),
          const SizedBox(height: 12),
          Text(
            'No calorie data available',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.getTextSecondary(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Start logging your meals to see progress',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.getTextMuted(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 48,
            color: Colors.red,
          ),
          const SizedBox(height: 12),
          Text(
            'Unable to load chart data',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.getTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationalMessage(AsyncValue<StreakSummary?> streakSummary) {
    return streakSummary.when(
      data: (summary) {
        final streak = summary?.currentStreak ?? 0;
        String message;
        Color messageColor;
        
        if (streak >= 7) {
          message = "Great job! Consistency is key, and you're mastering it!";
          messageColor = AppColors.accent;
        } else if (streak >= 3) {
          message = "You're building momentum! Keep up the great work!";
          messageColor = Colors.blue;
        } else if (streak >= 1) {
          message = "Good start! Every day counts towards your goal!";
          messageColor = Colors.orange;
        } else {
          message = "Ready to start your streak? Today is a great day to begin!";
          messageColor = AppColors.getTextSecondary(context);
        }
        
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: messageColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: messageColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Text(
            message,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: messageColor,
            ),
            textAlign: TextAlign.center,
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (error, stack) => const SizedBox.shrink(),
    );
  }
}

class CalorieLineChartPainter extends CustomPainter {
  final List<CalorieDataPoint> dataPoints;
  final BuildContext context;

  CalorieLineChartPainter(this.dataPoints, this.context);

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final paint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final pointPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill;

    final path = Path();
    
    // Calculate positions
    final maxCalories = dataPoints.map((p) => p.calories).reduce(math.max);
    final minCalories = dataPoints.map((p) => p.calories).reduce(math.min);
    final range = maxCalories - minCalories;
    
    // If all values are the same, add some padding
    final effectiveRange = range > 0 ? range : maxCalories * 0.1;
    final effectiveMin = range > 0 ? minCalories : maxCalories * 0.95;
    
    // Draw chart lines
    for (int i = 0; i < dataPoints.length; i++) {
      final point = dataPoints[i];
      final x = (i / (dataPoints.length - 1)) * size.width;
      final y = size.height - ((point.calories - effectiveMin) / effectiveRange) * (size.height - 40);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      
      // Draw point
      canvas.drawCircle(Offset(x, y), 4, pointPaint);
    }
    
    canvas.drawPath(path, paint);
    
    // Draw labels for selected points
    final labelInterval = math.max(1, dataPoints.length ~/ 7); // Show max 7 labels
    for (int i = 0; i < dataPoints.length; i += labelInterval) {
      final point = dataPoints[i];
      final x = (i / (dataPoints.length - 1)) * size.width;
      
      final textPainter = TextPainter(
        text: TextSpan(
          text: point.dayLabel,
          style: TextStyle(
            color: AppColors.getTextSecondary(context),
            fontSize: 10,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, size.height - 15),
      );
    }
    
    // Highlight the last point with a tooltip
    if (dataPoints.isNotEmpty) {
      final lastPoint = dataPoints.last;
      final x = size.width;
      final y = size.height - ((lastPoint.calories - effectiveMin) / effectiveRange) * (size.height - 40);
      
      // Draw tooltip
      final tooltipPaint = Paint()
        ..color = Colors.black87
        ..style = PaintingStyle.fill;
      
      final tooltipRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x - 60, y - 30),
          width: 100,
          height: 40,
        ),
        const Radius.circular(8),
      );
      
      canvas.drawRRect(tooltipRect, tooltipPaint);
      
      final tooltipTextPainter = TextPainter(
        text: TextSpan(
          children: [
            TextSpan(
              text: '${lastPoint.calories.toInt()} cal\n',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(
              text: lastPoint.date.toIso8601String().split('T')[0],
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
              ),
            ),
          ],
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      );
      tooltipTextPainter.layout();
      tooltipTextPainter.paint(
        canvas,
        Offset(x - 60 - tooltipTextPainter.width / 2, y - 30 - tooltipTextPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}