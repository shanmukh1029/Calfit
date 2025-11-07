import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:calfit/features/onboarding/onboarding_screen.dart';
import 'package:calfit/features/log/home_screen.dart';
import 'package:calfit/features/scan/enhanced_scan_screen.dart';
import 'package:calfit/features/search/search_screen.dart';
import 'package:calfit/features/history/history_screen.dart';
import 'package:calfit/features/profile/profile_screen.dart';
import 'package:calfit/features/auth/login_screen.dart';
import 'package:calfit/features/auth/password_reset_screen.dart';
import 'package:calfit/features/goals/goal_settings_screen.dart';
import 'package:calfit/features/food/add_food_screen.dart';
import 'package:calfit/features/profile/profile_completion_screen.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/services/auth_service.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      print('🧭 Router redirect called for: ${state.fullPath}');
      
      // For now, let's remove the redirect logic that was blocking navigation
      // The authentication check will be handled by the AuthController
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text('Navigation Error'),
            const SizedBox(height: 8),
            Text('Error: ${state.error}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/login'),
              child: const Text('Go to Login'),
            ),
          ],
        ),
      ),
    ),
    routes: <RouteBase>[
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/password-reset',
        builder: (context, state) => const PasswordResetScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreenView(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingFormScreen(),
      ),
      GoRoute(
        path: '/scan',
        builder: (context, state) => const EnhancedScanScreen(),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchFoodScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryScreen2Months(),
      ),
      GoRoute(
        path: '/history/:date',
        builder: (context, state) {
          final date = state.pathParameters['date']!;
          return HistoryDetailScreen(date: date);
        },
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/goals',
        builder: (context, state) => const GoalSettingsScreen(),
      ),
      GoRoute(
        path: '/add-food',
        builder: (context, state) {
          final selectedDate = state.uri.queryParameters['date'];
          final mealTypeStr = state.uri.queryParameters['mealType'];
          MealType? mealType;
          if (mealTypeStr != null) {
            mealType = MealType.values.firstWhere(
              (e) => e.name == mealTypeStr,
              orElse: () => MealType.breakfast,
            );
          }
          return AddFoodScreen(
            selectedDate: selectedDate,
            selectedMealType: mealType,
          );
        },
      ),
      GoRoute(
        path: '/profile-completion',
        builder: (context, state) => const ProfileCompletionScreen(),
      ),
    ],
  );
}
