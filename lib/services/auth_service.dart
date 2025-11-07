import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:calfit/data/models/models.dart' as models;

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

class AuthService {
  static const String baseUrl = 'http://localhost:3000/api'; // Backend URL
  String? _accessToken;
   
  AuthService();

  Future<models.User?> getCurrentUser() async {
    print('👤 AuthService.getCurrentUser() called');
    
    if (_accessToken == null) {
      print('❌ No access token available');
      return null;
    }
    
    print('🎫 Using token: ${_accessToken?.substring(0, 20)}...');
    print('🔗 API URL: $baseUrl/auth/me');
    
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: {
          'Authorization': 'Bearer $_accessToken',
          'Content-Type': 'application/json',
        },
      );
      
      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final user = data['user'];
        
        print('👤 User data parsed: ${user.toString()}');
        
        final userModel = models.User(
          id: user['id'],
          username: user['username'] ?? user['email'] ?? '',
          passwordHash: '',
          email: user['email'],
          name: user['name'],
          profileImageUrl: user['profile_image_url'],
          createdAt: DateTime.parse(user['created_at'] ?? DateTime.now().toIso8601String()),
          lastLoginAt: DateTime.now(),
        );
        
        print('✅ getCurrentUser SUCCESS - User: ${userModel.username}');
        return userModel;
      } else {
        print('❌ getCurrentUser FAILED - Status: ${response.statusCode}');
      }
    } catch (e) {
      print('💥 getCurrentUser EXCEPTION: $e');
      print('💥 Exception type: ${e.runtimeType}');
    }
    
    print('👤 getCurrentUser returning null');
    return null;
  }

  Future<bool> isLoggedIn() async {
    print('🔍 AuthService.isLoggedIn() called');
    
    if (_accessToken == null) {
      print('🎫 No token in memory, checking storage...');
      // Try to load from storage
      final prefs = await SharedPreferences.getInstance();
      _accessToken = prefs.getString('access_token');
      
      if (_accessToken != null) {
        print('🎫 Token found in storage: ${_accessToken?.substring(0, 20)}...');
      } else {
        print('🎫 No token found in storage');
      }
    } else {
      print('🎫 Token already in memory: ${_accessToken?.substring(0, 20)}...');
    }
    
    final result = _accessToken != null;
    print('📊 isLoggedIn result: $result');
    return result;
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

  Future<models.User?> login(String emailOrUsername, String password) async {
    print('🔐 LOGIN ATTEMPT STARTED');
    print('📧 Email/Username: $emailOrUsername');
    print('🔗 API URL: $baseUrl/auth/login');
    
    try {
      final requestBody = {
        'email': emailOrUsername, // Backend expects 'email' field but accepts username too
        'password': password,
      };
      
      print('📤 Request Body: ${json.encode(requestBody)}');
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );
      
      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _accessToken = data['token']; // MongoDB backend uses 'token' not 'session'
        
        print('🎫 Token received: ${_accessToken?.substring(0, 20)}...');
        
        // Save token to storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', _accessToken!);
        print('💾 Token saved to storage');
        
        final user = data['user'];
        print('👤 User data received: ${user.toString()}');
        
        final userModel = models.User(
          id: user['id'],
          username: user['username'] ?? user['email'] ?? '',
          passwordHash: '',
          email: user['email'],
          name: user['name'],
          profileImageUrl: user['profileImageUrl'],
          createdAt: DateTime.parse(user['createdAt'] ?? DateTime.now().toIso8601String()),
          lastLoginAt: DateTime.now(),
        );
        
        print('✅ LOGIN SUCCESS - User: ${userModel.username}');
        return userModel;
      } else {
        final error = json.decode(response.body);
        print('❌ LOGIN FAILED - Status: ${response.statusCode}');
        print('❌ Error message: ${error['message']}');
        throw Exception(error['message'] ?? 'Login failed');
      }
    } catch (e) {
      print('💥 LOGIN EXCEPTION: $e');
      print('💥 Exception type: ${e.runtimeType}');
    }
    print('🔐 LOGIN ATTEMPT ENDED - FAILED');
    return null;
  }

  Future<models.User?> register(String username, String password, String name, {String? email}) async {
    print('📝 REGISTRATION ATTEMPT STARTED');
    print('👤 Username: $username');
    print('📧 Email: ${email ?? username}');
    print('🏷️ Name: $name');
    print('🔗 API URL: $baseUrl/auth/register');
    
    try {
      final userEmail = email ?? username;
      
      final requestBody = {
        'email': userEmail,
        'password': password,
        'username': username,
        'name': name,
      };
      
      print('📤 Request Body: ${json.encode(requestBody)}');
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );
      
      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');
      
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        
        // Save token for immediate login after registration
        _accessToken = data['token'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', _accessToken!);
        
        print('🎫 Token received and saved: ${_accessToken?.substring(0, 20)}...');
        
        if (data['requires_verification'] == true) {
          print('📧 Email verification required for: $userEmail');
          // Return user but mark as unverified
        }
        
        final user = data['user'];
        print('👤 User data received: ${user.toString()}');
        
        final userModel = models.User(
          id: user['id'],
          username: user['username'],
          passwordHash: '',
          email: user['email'],
          name: user['name'],
          profileImageUrl: user['profileImageUrl'],
          createdAt: DateTime.parse(user['createdAt'] ?? DateTime.now().toIso8601String()),
          lastLoginAt: DateTime.now(),
        );
        
        print('✅ REGISTRATION SUCCESS - User: ${userModel.username}');
        return userModel;
      } else {
        final error = json.decode(response.body);
        print('❌ REGISTRATION FAILED - Status: ${response.statusCode}');
        print('❌ Error message: ${error['message']}');
      }
    } catch (e) {
      print('💥 REGISTRATION EXCEPTION: $e');
      print('💥 Exception type: ${e.runtimeType}');
    }
    print('📝 REGISTRATION ATTEMPT ENDED - FAILED');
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
