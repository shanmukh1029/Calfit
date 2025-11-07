import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/services/auth_service.dart';
import 'package:calfit/services/streak_tracking_service.dart';
import 'package:calfit/services/profile_service.dart';

final foodEntryServiceProvider = Provider<FoodEntryService>((ref) {
  return FoodEntryService(ref);
});

class FoodEntryService {
  static const String baseUrl = 'http://localhost:3000/api';
  final Ref _ref;

  FoodEntryService(this._ref);

  Future<String?> _getAuthToken() async {
    final authService = _ref.read(authServiceProvider);
    return await authService.getAccessToken();
  }

  Map<String, String> _getHeaders(String? token) {
    final headers = {
      'Content-Type': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // Create a new food entry
  Future<DailyEntry?> createFoodEntry({
    required String date,
    required String name,
    required double qty,
    required double caloriesTotal,
    required MealType mealType,
    String? brand,
    String? foodBarcode,
    double? grams,
    double? proteinG,
    double? carbsG,
    double? fatG,
    double? fiberG,
    double? sugarG,
    double? sodiumMg,
    String? notes,
    String? photoPath,
    RecognitionSource source = RecognitionSource.manual,
    double? confidence,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        print('❌ No auth token available');
        return null;
      }

      final requestBody = {
        'date': date,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'name': name,
        'qty': qty,
        'caloriesTotal': caloriesTotal,
        'mealType': mealType.name,
        if (brand != null) 'brand': brand,
        if (foodBarcode != null) 'foodBarcode': foodBarcode,
        if (grams != null) 'grams': grams,
        if (proteinG != null) 'proteinG': proteinG,
        if (carbsG != null) 'carbsG': carbsG,
        if (fatG != null) 'fatG': fatG,
        if (fiberG != null) 'fiberG': fiberG,
        if (sugarG != null) 'sugarG': sugarG,
        if (sodiumMg != null) 'sodiumMg': sodiumMg,
        if (notes != null) 'notes': notes,
        if (photoPath != null) 'photoPath': photoPath,
        'source': _mapSourceToBackend(source),
        if (confidence != null) 'confidence': confidence,
      };

      print('🍎 Creating food entry: ${json.encode(requestBody)}');

      final response = await http.post(
        Uri.parse('$baseUrl/user-food-entries'),
        headers: _getHeaders(token),
        body: json.encode(requestBody),
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        final entry = data['entry'];
        
        final dailyEntry = DailyEntry.fromMap({
          'id': entry['id'],
          'user_id': entry['user_id'],
          'date': entry['date'],
          'timestamp': entry['timestamp'],
          'food_barcode': entry['food_barcode'],
          'name': entry['name'],
          'brand': entry['brand'],
          'qty': entry['qty'],
          'grams': entry['grams'],
          'calories_total': entry['calories_total'],
          'protein_g': entry['protein_g'],
          'carbs_g': entry['carbs_g'],
          'fat_g': entry['fat_g'],
          'fiber_g': entry['fiber_g'],
          'sugar_g': entry['sugar_g'],
          'sodium_mg': entry['sodium_mg'],
          'meal_type': entry['meal_type'],
          'notes': entry['notes'],
          'photo_path': entry['photo_path'],
          'source': entry['source'],
          'confidence': entry['confidence'],
        });

        // Update streak tracking after creating food entry
        await _updateStreakForDate(date);
        
        return dailyEntry;
      } else {
        final error = json.decode(response.body);
        print('❌ Create food entry failed: ${error['message']}');
        throw Exception(error['message'] ?? 'Failed to create food entry');
      }
    } catch (e) {
      print('💥 Create food entry exception: $e');
      throw Exception('Failed to create food entry: $e');
    }
  }

  // Get food entries for a specific date
  Future<List<DailyEntry>> getFoodEntriesForDate(String date) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        print('❌ No auth token available');
        return [];
      }

      final response = await http.get(
        Uri.parse('$baseUrl/user-food-entries?date=$date'),
        headers: _getHeaders(token),
      );

      print('📥 Get entries response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final entries = data['entries'] as List;
        
        return entries.map((entry) => DailyEntry.fromMap({
          'id': entry['id'],
          'user_id': entry['user_id'],
          'date': entry['date'],
          'timestamp': entry['timestamp'],
          'food_barcode': entry['food_barcode'],
          'name': entry['name'],
          'brand': entry['brand'],
          'qty': entry['qty'],
          'grams': entry['grams'],
          'calories_total': entry['calories_total'],
          'protein_g': entry['protein_g'],
          'carbs_g': entry['carbs_g'],
          'fat_g': entry['fat_g'],
          'fiber_g': entry['fiber_g'],
          'sugar_g': entry['sugar_g'],
          'sodium_mg': entry['sodium_mg'],
          'meal_type': entry['meal_type'],
          'notes': entry['notes'],
          'photo_path': entry['photo_path'],
          'source': entry['source'],
          'confidence': entry['confidence'],
        })).toList();
      } else {
        print('❌ Get entries failed: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('💥 Get entries exception: $e');
      return [];
    }
  }

  // Get daily totals for a specific date
  Future<Map<String, double>> getDailyTotals(String date) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        print('❌ No auth token available');
        return {};
      }

      final response = await http.get(
        Uri.parse('$baseUrl/user-food-entries/daily-totals/$date'),
        headers: _getHeaders(token),
      );

      print('📊 Daily totals response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final totals = data['totals'];
        
        return {
          'calories': (totals['calories'] as num?)?.toDouble() ?? 0.0,
          'protein': (totals['protein'] as num?)?.toDouble() ?? 0.0,
          'carbs': (totals['carbs'] as num?)?.toDouble() ?? 0.0,
          'fat': (totals['fat'] as num?)?.toDouble() ?? 0.0,
          'fiber': (totals['fiber'] as num?)?.toDouble() ?? 0.0,
          'sugar': (totals['sugar'] as num?)?.toDouble() ?? 0.0,
          'sodium': (totals['sodium'] as num?)?.toDouble() ?? 0.0,
        };
      } else {
        print('❌ Get daily totals failed: ${response.statusCode}');
        return {};
      }
    } catch (e) {
      print('💥 Get daily totals exception: $e');
      return {};
    }
  }

  // Update a food entry
  Future<DailyEntry?> updateFoodEntry(String entryId, Map<String, dynamic> updates) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        print('❌ No auth token available');
        return null;
      }

      final response = await http.put(
        Uri.parse('$baseUrl/user-food-entries/$entryId'),
        headers: _getHeaders(token),
        body: json.encode(updates),
      );

      print('📝 Update entry response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final entry = data['entry'];
        
        final dailyEntry = DailyEntry.fromMap({
          'id': entry['id'],
          'user_id': entry['user_id'],
          'date': entry['date'],
          'timestamp': entry['timestamp'],
          'food_barcode': entry['food_barcode'],
          'name': entry['name'],
          'brand': entry['brand'],
          'qty': entry['qty'],
          'grams': entry['grams'],
          'calories_total': entry['calories_total'],
          'protein_g': entry['protein_g'],
          'carbs_g': entry['carbs_g'],
          'fat_g': entry['fat_g'],
          'fiber_g': entry['fiber_g'],
          'sugar_g': entry['sugar_g'],
          'sodium_mg': entry['sodium_mg'],
          'meal_type': entry['meal_type'],
          'notes': entry['notes'],
          'photo_path': entry['photo_path'],
          'source': entry['source'],
          'confidence': entry['confidence'],
        });

        // Update streak tracking after updating food entry
        await _updateStreakForDate(entry['date']);
        
        return dailyEntry;
      } else {
        final error = json.decode(response.body);
        print('❌ Update food entry failed: ${error['message']}');
        throw Exception(error['message'] ?? 'Failed to update food entry');
      }
    } catch (e) {
      print('💥 Update food entry exception: $e');
      throw Exception('Failed to update food entry: $e');
    }
  }

  // Delete a food entry
  Future<bool> deleteFoodEntry(String entryId) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        print('❌ No auth token available');
        return false;
      }

      // Get the entry details before deleting to know which date to update
      String? entryDate;
      try {
        final getResponse = await http.get(
          Uri.parse('$baseUrl/user-food-entries/$entryId'),
          headers: _getHeaders(token),
        );
        if (getResponse.statusCode == 200) {
          final data = json.decode(getResponse.body);
          entryDate = data['entry']['date'];
        }
      } catch (e) {
        print('⚠️ Could not get entry date before deletion: $e');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/user-food-entries/$entryId'),
        headers: _getHeaders(token),
      );

      print('🗑️ Delete entry response: ${response.statusCode}');

      if (response.statusCode == 200) {
        // Update streak tracking after deleting food entry
        if (entryDate != null) {
          await _updateStreakForDate(entryDate);
        }
        return true;
      } else {
        final error = json.decode(response.body);
        print('❌ Delete food entry failed: ${error['message']}');
        return false;
      }
    } catch (e) {
      print('💥 Delete food entry exception: $e');
      return false;
    }
  }

  // Update streak tracking after food entry changes
  Future<void> _updateStreakForDate(String date) async {
    try {
      final authService = _ref.read(authServiceProvider);
      final userId = await authService.getCurrentUserId();
      if (userId == null) return;

      // Get daily totals for the date
      final totals = await getDailyTotals(date);
      final totalCalories = totals['calories'] ?? 0.0;

      // Get user's daily calorie goal
      final profileService = _ref.read(profileServiceProvider);
      final userProfile = await profileService.getProfile();
      final dailyGoal = (userProfile?['dailyCalorieGoal'] as int?)?.toDouble() ?? 2000.0;

      // Update streak
      final streakService = _ref.read(streakTrackingServiceProvider);
      final result = await streakService.updateStreakForFoodEntry(
        userId: userId,
        date: DateTime.parse(date),
        totalCalories: totalCalories,
        dailyGoal: dailyGoal,
      );

      print('🔥 Streak updated for $date: ${result.record.goalAchieved ? "Goal achieved" : "Goal missed"}');
      if (result.streakReset) {
        print('💥 Streak reset: ${result.resetReason}');
      }
    } catch (e) {
      print('❌ Failed to update streak: $e');
      // Don't throw error - streak tracking shouldn't break food entry operations
    }
  }

  String _mapSourceToBackend(RecognitionSource source) {
    switch (source) {
      case RecognitionSource.manual:
        return 'manual';
      case RecognitionSource.barcode:
        return 'barcode';
      case RecognitionSource.foodPhoto:
        return 'photo';
      case RecognitionSource.nutritionLabel:
        return 'api';
    }
  }
}