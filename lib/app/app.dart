import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:calfit/app/router.dart';
import 'package:calfit/theme/app_theme.dart';
import 'package:calfit/providers/theme_provider.dart' as theme_provider;

final goRouterProvider = Provider<GoRouter>((ref) {
  return createRouter();
});

class CalFitApp extends ConsumerWidget {
  const CalFitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final themeMode = ref.watch(theme_provider.themeProvider);
    
    return MaterialApp.router(
      title: 'CalFit',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode == theme_provider.ThemeMode.light 
        ? ThemeMode.light
        : themeMode == theme_provider.ThemeMode.dark
          ? ThemeMode.dark
          : ThemeMode.system,
      routerConfig: router,
    );
  }
}