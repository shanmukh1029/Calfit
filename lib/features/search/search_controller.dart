import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calfit/core/date.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/data/repo/food_repo.dart';
import 'package:calfit/data/repo/log_repo.dart';
import 'package:calfit/services/auth_service.dart';
import 'package:calfit/features/log/home_controller.dart';

class SearchState {
  final String query;
  final List<Object> results; // FoodProduct or String suggestion
  const SearchState({this.query = '', this.results = const []});
}

final searchControllerProvider =
    AsyncNotifierProvider<SearchController, SearchState>(SearchController.new);

class SearchController extends AsyncNotifier<SearchState> {
  @override
  Future<SearchState> build() async => const SearchState();

  Future<void> search(String query) async {
    state = const AsyncLoading();
    final repo = ref.read(foodRepositoryProvider);
    final products = await repo.searchLocal(query);
    state = AsyncData(SearchState(query: query, results: products));
  }

  Future<void> addCustom({
    required String name,
    required double calories,
    required MealType mealType,
    String? photoPath,
  }) async {
    try {
      final authService = ref.read(authServiceProvider);
      final userId = await authService.getCurrentUserId() ?? 'demo_user';
      if (userId.isEmpty) throw Exception('User not logged in');
      
      // Validate input
      if (name.trim().isEmpty) throw Exception('Food name cannot be empty');
      if (calories <= 0) throw Exception('Calories must be greater than 0');
      
      final entry = DailyEntry(
        userId: userId,
        date: todayIso(),
        timestamp: DateTime.now().millisecondsSinceEpoch,
        foodBarcode: null,
        name: name.trim(),
        brand: null,
        qty: 1,
        grams: null,
        caloriesTotal: calories,
        mealType: mealType,
        notes: null,
        photoPath: photoPath,
      );
      await ref.read(logRepositoryProvider).addEntry(entry);
      // Refresh home screen data
      ref.invalidate(homeControllerProvider);
    } catch (e) {
      // Re-throw with more context
      throw Exception('Failed to add custom food item: ${e.toString()}');
    }
  }
}
