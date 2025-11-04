import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:calfit/core/app_colors.dart';

class GlassNavBar extends StatelessWidget {
  final int currentIndex;

  const GlassNavBar({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          // More visible background
          color: AppColors.getSurface(context).withOpacity(0.98),
          borderRadius: BorderRadius.circular(35),
          border: Border.all(
            color: AppColors.accent.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 25,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: AppColors.accent.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: Row(
          children: [
            _buildNavItem(
              context: context,
              icon: Icons.home_rounded,
              label: 'Home',
              route: '/',
              index: 0,
            ),
            _buildNavItem(
              context: context,
              icon: Icons.qr_code_scanner_rounded,
              label: 'Scan',
              route: '/scan',
              index: 1,
            ),
            _buildNavItem(
              context: context,
              icon: Icons.history_rounded,
              label: 'History',
              route: '/history',
              index: 2,
            ),
            _buildNavItem(
              context: context,
              icon: Icons.person_rounded,
              label: 'Profile',
              route: '/profile',
              index: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String route,
    required int index,
  }) {
    final isActive = currentIndex == index;
    
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Navigate to all screens
            try {
              context.go(route);
            } catch (e) {
              print('Navigation error to $route: $e');
            }
          },
          borderRadius: BorderRadius.circular(35),
          splashColor: AppColors.accent.withOpacity(0.1),
          highlightColor: AppColors.accent.withOpacity(0.05),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: isActive 
                ? AppColors.accent.withOpacity(0.15)
                : Colors.transparent,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  child: Icon(
                    icon,
                    color: isActive 
                      ? AppColors.accent 
                      : AppColors.getTextSecondary(context),
                    size: isActive ? 22 : 20,
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 150),
                  style: TextStyle(
                    fontSize: isActive ? 12 : 11,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    color: isActive 
                      ? AppColors.accent 
                      : AppColors.getTextSecondary(context),
                  ),
                  child: Text(label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


}
