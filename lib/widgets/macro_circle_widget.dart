import 'package:flutter/material.dart';
import 'package:calfit/core/app_colors.dart';

class MacroCirclesRow extends StatelessWidget {
  final double protein;
  final double carbs;
  final double fat;
  final double proteinGoal;
  final double carbsGoal;
  final double fatGoal;
  final Function(String) onMacroTap;

  const MacroCirclesRow({
    super.key,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.proteinGoal,
    required this.carbsGoal,
    required this.fatGoal,
    required this.onMacroTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildMacroCircle(
            context,
            'Protein',
            protein,
            proteinGoal,
            Colors.blue,
            'protein',
          ),
          _buildMacroCircle(
            context,
            'Carbs',
            carbs,
            carbsGoal,
            Colors.orange,
            'carbs',
          ),
          _buildMacroCircle(
            context,
            'Fat',
            fat,
            fatGoal,
            Colors.purple,
            'fat',
          ),
        ],
      ),
    );
  }

  Widget _buildMacroCircle(
    BuildContext context,
    String label,
    double current,
    double goal,
    Color color,
    String macroType,
  ) {
    final percentage = goal > 0 ? (current / goal).clamp(0.0, 1.0) : 0.0;
    
    return GestureDetector(
      onTap: () => onMacroTap(macroType),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.getSurface(context),
              boxShadow: AppColors.getCardShadow(context),
            ),
            child: Stack(
              children: [
                Center(
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(
                      value: percentage,
                      strokeWidth: 6,
                      backgroundColor: color.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${current.toInt()}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                      Text(
                        'g',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.getTextSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.getTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }
}