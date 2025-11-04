import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calfit/providers/theme_provider.dart' as theme_provider;
import 'package:calfit/core/app_colors.dart';

class ThemeSelectorWidget extends ConsumerWidget {
  const ThemeSelectorWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(theme_provider.themeProvider);
    final themeNotifier = ref.read(theme_provider.themeProvider.notifier);

    return Container(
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.palette,
                color: AppColors.accent,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Theme Settings',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.getTextPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Light Mode Option
          _buildThemeOption(
            context: context,
            title: 'Light Mode',
            subtitle: 'Clean and bright interface',
            icon: Icons.light_mode,
            isSelected: currentTheme == theme_provider.ThemeMode.light,
            onTap: () => themeNotifier.setTheme(theme_provider.ThemeMode.light),
          ),
          
          const SizedBox(height: 12),
          
          // Dark Mode Option
          _buildThemeOption(
            context: context,
            title: 'Dark Mode',
            subtitle: 'Easy on the eyes',
            icon: Icons.dark_mode,
            isSelected: currentTheme == theme_provider.ThemeMode.dark,
            onTap: () => themeNotifier.setTheme(theme_provider.ThemeMode.dark),
          ),
          
          const SizedBox(height: 12),
          
          // System Mode Option
          _buildThemeOption(
            context: context,
            title: 'System Default',
            subtitle: 'Follow device settings',
            icon: Icons.settings_system_daydream,
            isSelected: currentTheme == theme_provider.ThemeMode.system,
            onTap: () => themeNotifier.setTheme(theme_provider.ThemeMode.system),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected 
            ? AppColors.accent.withOpacity(0.1)
            : AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected 
              ? AppColors.accent
              : AppColors.getBorder(context),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Custom Checkbox
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected 
                    ? AppColors.accent
                    : AppColors.getTextMuted(context),
                  width: 2,
                ),
                color: isSelected 
                  ? AppColors.accent
                  : Colors.transparent,
              ),
              child: isSelected
                ? const Icon(
                    Icons.check,
                    size: 16,
                    color: Colors.white,
                  )
                : null,
            ),
            
            const SizedBox(width: 16),
            
            // Icon
            Icon(
              icon,
              color: isSelected 
                ? AppColors.accent
                : AppColors.getTextPrimary(context),
              size: 24,
            ),
            
            const SizedBox(width: 16),
            
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected 
                        ? AppColors.getTextPrimary(context)
                        : AppColors.getTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected 
                        ? AppColors.getTextSecondary(context)
                        : AppColors.getTextSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}