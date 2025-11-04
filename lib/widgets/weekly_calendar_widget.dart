import 'package:flutter/material.dart';
import 'package:calfit/core/app_colors.dart';

class WeeklyCalendarWidget extends StatelessWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;
  final Set<DateTime> daysWithData;

  const WeeklyCalendarWidget({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    required this.daysWithData,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    
    return Container(
      height: 80,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(7, (index) {
          final date = startOfWeek.add(Duration(days: index));
          final isSelected = date.day == selectedDate.day && 
                           date.month == selectedDate.month;
          final hasData = daysWithData.any((d) => 
            d.day == date.day && d.month == date.month);
          
          return GestureDetector(
            onTap: () => onDateSelected(date),
            child: Container(
              width: 40,
              height: 60,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    ['M', 'T', 'W', 'T', 'F', 'S', 'S'][index],
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected ? Colors.white : AppColors.getTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : AppColors.getTextPrimary(context),
                    ),
                  ),
                  if (hasData)
                    Container(
                      width: 4,
                      height: 4,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}