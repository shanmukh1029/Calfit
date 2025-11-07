import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/services/auth_service.dart';

final profileServiceProvider = Provider<ProfileService>((ref) {
  return ProfileService(ref);
});

class ProfileService {
  static const String baseUrl = 'http://localhost:3000/api';
  final Ref _ref;

  ProfileService(this._ref);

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

  // Update user profile
  Future<bool> updateProfile({
    Sex? sex,
    DateTime? birthdate,
    double? heightCm,
    double? weightKg,
    ActivityLevel? activityLevel,
    int? dailyCalorieGoal,
    String? profileImageUrl,
  }) async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        print('❌ No auth token available');
        return false;
      }

      final requestBody = <String, dynamic>{};
      
      if (sex != null) {
        requestBody['sex'] = sex.name;
      }
      if (birthdate != null) {
        requestBody['birthdate'] = birthdate.toIso8601String();
      }
      if (heightCm != null) {
        requestBody['heightCm'] = heightCm;
      }
      if (weightKg != null) {
        requestBody['weightKg'] = weightKg;
      }
      if (activityLevel != null) {
        requestBody['activityLevel'] = _mapActivityLevelToBackend(activityLevel);
      }
      if (dailyCalorieGoal != null) {
        requestBody['dailyCalorieGoal'] = dailyCalorieGoal;
      }
      if (profileImageUrl != null) {
        requestBody['profileImageUrl'] = profileImageUrl;
      }

      print('👤 Updating profile: ${json.encode(requestBody)}');

      final response = await http.put(
        Uri.parse('$baseUrl/users/profile'),
        headers: _getHeaders(token),
        body: json.encode(requestBody),
      );

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Profile updated successfully');
        return true;
      } else {
        final error = json.decode(response.body);
        print('❌ Profile update failed: ${error['message']}');
        return false;
      }
    } catch (e) {
      print('💥 Profile update exception: $e');
      return false;
    }
  }

  // Get user profile
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final token = await _getAuthToken();
      if (token == null) {
        print('❌ No auth token available');
        return null;
      }

      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: _getHeaders(token),
      );

      print('📥 Get profile response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['user'];
      } else {
        print('❌ Get profile failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('💥 Get profile exception: $e');
      return null;
    }
  }

  // Check if profile is complete
  Future<bool> isProfileComplete() async {
    try {
      final profile = await getProfile();
      if (profile == null) return false;

      // Check if required fields are present
      return profile['sex'] != null &&
             profile['birthdate'] != null &&
             profile['heightCm'] != null &&
             profile['weightKg'] != null &&
             profile['dailyCalorieGoal'] != null;
    } catch (e) {
      print('💥 Profile completeness check exception: $e');
      return false;
    }
  }

  String _mapActivityLevelToBackend(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary:
        return 'sedentary';
      case ActivityLevel.lightlyActive:
        return 'lightly_active';
      case ActivityLevel.moderatelyActive:
        return 'moderately_active';
      case ActivityLevel.veryActive:
        return 'very_active';
      case ActivityLevel.extraActive:
        return 'extra_active';
    }
  }
}