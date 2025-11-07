import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/core/date.dart';
import 'package:calfit/core/app_colors.dart';
import 'package:calfit/widgets/optimized_glass_nav_bar.dart';
import 'package:calfit/widgets/static_background.dart';
import 'package:calfit/services/food_entry_service.dart';

class HistoryScreen2Months extends ConsumerStatefulWidget {
  const HistoryScreen2Months({super.key});

  @override
  ConsumerState<HistoryScreen2Months> createState() => _HistoryScreen2MonthsState();
}

class _HistoryScreen2MonthsState extends ConsumerState<HistoryScreen2Months> {
  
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'History',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.getTextPrimary(context),
                            ),
                          ),
                          Text(
                            'Your food logging history',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.getTextSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: _buildHistoryList(),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const OptimizedGlassNavBar(currentIndex: 2),
    );
  }

  Widget _buildHistoryList() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = <DateTime>[];
    
    // Generate last 60 days
    for (int i = 0; i < 60; i++) {
      days.add(today.subtract(Duration(days: i)));
    }

    return FutureBuilder<List<DateTime>>(
      future: _getDaysWithEntries(days),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          );
        }

        final daysWithEntries = snapshot.data ?? [];
        
        if (daysWithEntries.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.getSurface(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.history,
                    size: 48,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'No History Yet',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.getTextPrimary(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Start logging your meals to see your history here!',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.getTextSecondary(context),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => context.go('/add-food'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Food'),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: daysWithEntries.length,
          itemBuilder: (context, index) {
            final date = daysWithEntries[index];
            final dateStr = isoDate(date);
            final isToday = date.day == now.day && date.month == now.month && date.year == now.year;
            
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: FutureBuilder<Map<String, dynamic>>(
                future: ref.read(foodEntryServiceProvider).getDailyTotals(dateStr),
                builder: (context, snapshot) {
                  final totals = snapshot.data;
                  final hasData = totals != null && (totals['calories'] ?? 0.0) > 0;
                  
                  if (!hasData) return const SizedBox.shrink();
                  
                  return InkWell(
                    onTap: () => context.push('/history/$dateStr'),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.getCardBackground(context),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isToday ? AppColors.accent : AppColors.getBorder(context),
                          width: isToday ? 2 : 1,
                        ),
                        boxShadow: AppColors.getCardShadow(context),
                      ),
                      child: Row(
                        children: [
                          // Date Column
                          SizedBox(
                            width: 60,
                            child: Column(
                              children: [
                                Text(
                                  _getDayName(date),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.getTextSecondary(context),
                                    letterSpacing: 1,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isToday ? AppColors.accent : AppColors.getSurface(context),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isToday ? AppColors.accent : AppColors.getBorder(context),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${date.day}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: isToday ? Colors.white : AppColors.getTextPrimary(context),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _getMonthName(date),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.getTextMuted(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(width: 20),
                          
                          // Content Column
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _getFullDateString(date),
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.getTextPrimary(context),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFF10B981), Color(0xFF059669)],
                                        ),
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: Text(
                                        '${(totals['calories'] ?? 0.0).toStringAsFixed(0)} kcal',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.restaurant_menu, size: 16, color: AppColors.getTextSecondary(context)),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Food entries logged',
                                      style: TextStyle(fontSize: 14, color: AppColors.getTextSecondary(context)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    if (totals['protein'] != null) ...[
                                      _buildMacroChip('P: ${(totals['protein'] ?? 0.0).toInt()}g', Colors.blue),
                                      const SizedBox(width: 6),
                                    ],
                                    if (totals['carbs'] != null) ...[
                                      _buildMacroChip('C: ${(totals['carbs'] ?? 0.0).toInt()}g', Colors.green),
                                      const SizedBox(width: 6),
                                    ],
                                    if (totals['fat'] != null) ...[
                                      _buildMacroChip('F: ${(totals['fat'] ?? 0.0).toInt()}g', Colors.purple),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          
                          Icon(Icons.arrow_forward_ios, color: AppColors.getTextMuted(context), size: 16),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Future<List<DateTime>> _getDaysWithEntries(List<DateTime> allDays) async {
    final daysWithEntries = <DateTime>[];
    
    for (final date in allDays) {
      final dateStr = isoDate(date);
      try {
        final totals = await ref.read(foodEntryServiceProvider).getDailyTotals(dateStr);
        final hasData = totals != null && (totals['calories'] ?? 0.0) > 0;
        
        if (hasData) {
          daysWithEntries.add(date);
        }
      } catch (e) {
        continue;
      }
    }
    
    return daysWithEntries;
  }

  String _getDayName(DateTime date) {
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return days[date.weekday - 1];
  }

  String _getMonthName(DateTime date) {
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    return months[date.month - 1];
  }

  String _getFullDateString(DateTime date) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June',
                   'July', 'August', 'September', 'October', 'November', 'December'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Widget _buildMacroChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// Detail screen for a specific date
class HistoryDetailScreen extends ConsumerStatefulWidget {
  final String date;
  
  const HistoryDetailScreen({super.key, required this.date});

  @override
  ConsumerState<HistoryDetailScreen> createState() => _HistoryDetailScreenState();
}

class _HistoryDetailScreenState extends ConsumerState<HistoryDetailScreen> {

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
                        onPressed: () => context.go('/history'),
                        icon: Icon(Icons.arrow_back, color: AppColors.getTextPrimary(context)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily Log',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.getTextPrimary(context),
                            ),
                          ),
                          Text(
                            widget.date,
                            style: TextStyle(fontSize: 16, color: AppColors.getTextSecondary(context)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: FutureBuilder<List<DailyEntry>>(
                  future: ref.read(foodEntryServiceProvider).getFoodEntriesForDate(widget.date),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: AppColors.accent));
                    }
                    
                    final entries = snapshot.data ?? [];
                    
                    if (entries.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: AppColors.getSurface(context),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.restaurant_menu, size: 48, color: AppColors.getTextSecondary(context)),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'No entries for this day',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.getTextPrimary(context),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Start tracking your meals to see them here!',
                              style: TextStyle(fontSize: 16, color: AppColors.getTextSecondary(context)),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                              onPressed: () => context.go('/add-food?date=${widget.date}'),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                foregroundColor: Colors.black,
                              ),
                              icon: const Icon(Icons.add),
                              label: const Text('Add Food'),
                            ),
                          ],
                        ),
                      );
                    }
                    
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Daily Summary Card
                          FutureBuilder<Map<String, dynamic>>(
                            future: ref.read(foodEntryServiceProvider).getDailyTotals(widget.date),
                            builder: (context, totalsSnapshot) {
                              final totals = totalsSnapshot.data;
                              if (totals != null) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 24),
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: AppColors.getSurface(context),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: AppColors.getCardShadow(context),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(Icons.analytics, color: AppColors.accent, size: 20),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Daily Summary',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.getTextPrimary(context),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _buildSummaryItem(
                                              context,
                                              'Calories',
                                              '${(totals['calories'] ?? 0.0).toInt()}',
                                              'kcal',
                                              Colors.orange,
                                              Icons.local_fire_department,
                                            ),
                                          ),
                                          Expanded(
                                            child: _buildSummaryItem(
                                              context,
                                              'Protein',
                                              '${(totals['protein'] ?? 0.0).toInt()}',
                                              'g',
                                              Colors.blue,
                                              Icons.fitness_center,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _buildSummaryItem(
                                              context,
                                              'Carbs',
                                              '${(totals['carbs'] ?? 0.0).toInt()}',
                                              'g',
                                              Colors.green,
                                              Icons.grain,
                                            ),
                                          ),
                                          Expanded(
                                            child: _buildSummaryItem(
                                              context,
                                              'Fat',
                                              '${(totals['fat'] ?? 0.0).toInt()}',
                                              'g',
                                              Colors.purple,
                                              Icons.opacity,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                          
                          // Meals organized by type
                          ..._buildMealSections(entries),
                          
                          const SizedBox(height: 20),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(BuildContext context, String label, String value, String unit, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.getTextPrimary(context),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            unit,
            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildMealSections(List<DailyEntry> entries) {
    // Group entries by meal type
    final Map<MealType, List<DailyEntry>> mealGroups = {};
    for (final entry in entries) {
      if (!mealGroups.containsKey(entry.mealType)) {
        mealGroups[entry.mealType] = [];
      }
      mealGroups[entry.mealType]!.add(entry);
    }

    // Sort meal types in logical order
    final mealOrder = [MealType.breakfast, MealType.lunch, MealType.dinner, MealType.snack];
    final sections = <Widget>[];

    for (final mealType in mealOrder) {
      if (mealGroups.containsKey(mealType)) {
        final mealEntries = mealGroups[mealType]!;
        // Sort entries by timestamp within each meal
        mealEntries.sort((a, b) => a.timestamp.compareTo(b.timestamp));

        sections.add(_buildMealSection(mealType, mealEntries));
        sections.add(const SizedBox(height: 20));
      }
    }

    return sections;
  }

  Widget _buildMealSection(MealType mealType, List<DailyEntry> entries) {
    final mealColor = _getMealTypeColor(mealType);
    final mealIcon = _getMealTypeIcon(mealType);
    final mealLabel = _getMealTypeLabel(mealType);

    // Calculate meal totals
    double mealCalories = 0;
    for (final entry in entries) {
      mealCalories += entry.caloriesTotal;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Meal header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: mealColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: mealColor.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: mealColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(mealIcon, color: mealColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mealLabel,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.getTextPrimary(context),
                      ),
                    ),
                    Text(
                      '${entries.length} item${entries.length != 1 ? 's' : ''}',
                      style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: mealColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${mealCalories.toInt()} kcal',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: mealColor),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        
        // Meal entries
        ...entries.map((entry) => _buildEntryCard(entry)),
      ],
    );
  }

  Widget _buildEntryCard(DailyEntry entry) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppColors.getCardShadow(context),
      ),
      child: Row(
        children: [
          // Food icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getMealTypeColor(entry.mealType).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.fastfood,
              color: _getMealTypeColor(entry.mealType),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          
          // Food details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.getTextPrimary(context),
                  ),
                ),
                if (entry.brand != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    entry.brand!,
                    style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${entry.qty}x',
                      style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                    ),
                    if (entry.grams != null && entry.grams! > 0) ...[
                      Text(
                        ' • ${entry.grams!.toInt()}g',
                        style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                      ),
                    ],
                    const SizedBox(width: 8),
                    Text(
                      _formatEntryTime(entry.timestamp),
                      style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Nutrition info
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${entry.caloriesTotal.toInt()} kcal',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.orange),
                ),
              ),
              if (entry.proteinG != null && entry.proteinG! > 0) ...[
                const SizedBox(height: 4),
                Text(
                  '${entry.proteinG!.toInt()}g protein',
                  style: TextStyle(fontSize: 10, color: AppColors.getTextSecondary(context)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _formatEntryTime(int timestamp) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Color _getMealTypeColor(MealType mealType) {
    switch (mealType) {
      case MealType.breakfast: return Colors.orange;
      case MealType.lunch: return Colors.green;
      case MealType.dinner: return Colors.purple;
      case MealType.snack: return Colors.blue;
    }
  }

  String _getMealTypeLabel(MealType mealType) {
    switch (mealType) {
      case MealType.breakfast: return 'Breakfast';
      case MealType.lunch: return 'Lunch';
      case MealType.dinner: return 'Dinner';
      case MealType.snack: return 'Snack';
    }
  }

  IconData _getMealTypeIcon(MealType mealType) {
    switch (mealType) {
      case MealType.breakfast: return Icons.wb_sunny;
      case MealType.lunch: return Icons.wb_sunny_outlined;
      case MealType.dinner: return Icons.nightlight_round;
      case MealType.snack: return Icons.local_pizza;
    }
  }
}