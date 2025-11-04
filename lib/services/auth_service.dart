import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:calfit/data/models/models.dart' as models;

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

class AuthService {
  static const String baseUrl = 'http://192.168.29.76:3000/api'; // Change to your backend URL
  String? _accessToken;
  
  AuthService();

  Future<models.User?> getCurrentUser() async {
    if (_accessToken == null) return null;
    
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: {
          'Authorization': 'Bearer $_accessToken',
          'Content-Type': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final user = data['user'];
        
        return models.User(
          id: user['id'],
          username: user['username'] ?? user['email'] ?? '',
          passwordHash: '',
          email: user['email'],
          name: user['name'],
          profileImageUrl: user['profile_image_url'],
          createdAt: DateTime.parse(user['created_at'] ?? DateTime.now().toIso8601String()),
          lastLoginAt: DateTime.now(),
        );
      }
    } catch (e) {
      print('Get current user error: $e');
    }
    return null;
  }

  Future<bool> isLoggedIn() async {
    if (_accessToken == null) {
      // Try to load from storage
      final prefs = await SharedPreferences.getInstance();
      _accessToken = prefs.getString('access_token');
    }
    return _accessToken != null;
  }

  Future<String?> getCurrentUserId() async {
    final user = await getCurrentUser();
    return user?.id;
  }

  Future<String?> getAccessToken() async {
    if (_accessToken == null) {
      // Try to load from storage
      final prefs = await SharedPreferences.getInstance();
      _accessToken = prefs.getString('access_token');
    }
    return _accessToken;
  }

  Future<models.User?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _accessToken = data['token']; // MongoDB backend uses 'token' not 'session'
        
        // Save token to storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', _accessToken!);
        
        final user = data['user'];
        return models.User(
          id: user['id'],
          username: user['username'] ?? user['email'] ?? '',
          passwordHash: '',
          email: user['email'],
          name: user['name'],
          profileImageUrl: user['profileImageUrl'],
          createdAt: DateTime.parse(user['createdAt'] ?? DateTime.now().toIso8601String()),
          lastLoginAt: DateTime.now(),
        );
      } else {
        final error = json.decode(response.body);
        print('Login error: ${error['message']}');
      }
    } catch (e) {
      print('Login error: $e');
    }
    return null;
  }

  Future<models.User?> register(String username, String password, String name, {String? email}) async {
    try {
      final userEmail = email ?? username;
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': userEmail,
          'password': password,
          'username': username,
          'name': name,
        }),
      );
      
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        
        // Save token for immediate login after registration
        _accessToken = data['token'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', _accessToken!);
        
        if (data['requires_verification'] == true) {
          print('📧 Email verification required for: $userEmail');
          // Return user but mark as unverified
        }
        
        final user = data['user'];
        return models.User(
          id: user['id'],
          username: user['username'],
          passwordHash: '',
          email: user['email'],
          name: user['name'],
          profileImageUrl: user['profileImageUrl'],
          createdAt: DateTime.parse(user['createdAt'] ?? DateTime.now().toIso8601String()),
          lastLoginAt: DateTime.now(),
        );
      } else {
        final error = json.decode(response.body);
        print('Registration error: ${error['message']}');
      }
    } catch (e) {
      print('Registration error: $e');
    }
    return null;
  }

  // Complete registration after email verification
  Future<models.User?> completeRegistration(String username, String name, String email) async {
    try {
      if (_accessToken == null) {
        throw Exception('No authenticated user found');
      }
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/complete-registration'),
        headers: {
          'Authorization': 'Bearer $_accessToken',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'username': username,
          'name': name,
        }),
      );
      
      if (response.statusCode == 200) {
        print('✅ Registration completed');
        return await getCurrentUser();
      } else {
        final error = json.decode(response.body);
        print('Complete registration error: ${error['message']}');
      }
    } catch (e) {
      print('Complete registration error: $e');
    }
    return null;
  }



  Future<void> logout() async {
    try {
      if (_accessToken != null) {
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: {
            'Authorization': 'Bearer $_accessToken',
            'Content-Type': 'application/json',
          },
        );
      }
    } catch (e) {
      print('Logout error: $e');
    } finally {
      _accessToken = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('access_token');
      await prefs.remove('refresh_token');
    }
  }

  // Email verification methods
  Future<bool> sendEmailVerification(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/resend-verification'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Send email verification error: $e');
      return false;
    }
  }

  Future<models.User?> verifyEmail(String email, String token) async {
    // This will be handled by deep links in the new system
    return await getCurrentUser();
  }

  Future<bool> isEmailVerified() async {
    final user = await getCurrentUser();
    return user != null;
  }

  Future<bool> resetPassword(String email, String newPassword) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Password reset error: $e');
      return false;
    }
  }
}
