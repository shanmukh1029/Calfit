import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:calfit/services/auth_service.dart';

class MongoDBConfig {
  static const String baseUrl = 'http://localhost:3000/api';
  
  static Future<void> initialize() async {
    // Test MongoDB connection on app startup
    try {
      final response = await http.get(Uri.parse('http://localhost:3000/health'));
      if (response.statusCode == 200) {
        print('✅ MongoDB backend connected successfully');
      } else {
        print('⚠️ MongoDB backend connection failed: ${response}');
      }
    } catch (e) {
      print('⚠️ MongoDB backend not available: $e');
      print('Make sure to run "npm run dev" in the backend folder');
    }
  }
}

// Provider for MongoDB HTTP client
final mongoDBProvider = Provider<MongoDBClient>((ref) {
  return MongoDBClient(ref);
});

class MongoDBClient {
  final String baseUrl = MongoDBConfig.baseUrl;
  final Ref _ref;
  
  // Simple cache to reduce duplicate requests
  final Map<String, Map<String, dynamic>?> _cache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  static const Duration _cacheExpiry = Duration(minutes: 2);
  
  MongoDBClient(this._ref);
  
  // Clear cache for specific endpoint or all cache
  void clearCache([String? endpoint]) {
    if (endpoint != null) {
      _cache.remove(endpoint);
      _cacheTimestamps.remove(endpoint);
    } else {
      _cache.clear();
      _cacheTimestamps.clear();
    }
  }
  
  Future<String?> _getAuthToken() async {
    try {
      final authService = _ref.read(authServiceProvider);
      return await authService.getAccessToken();
    } catch (e) {
      print('Error getting auth token: $e');
      return null;
    }
  }
  
  Future<Map<String, dynamic>?> get(String endpoint, {String? token}) async {
    // Check cache first
    final cacheKey = endpoint;
    final cachedTime = _cacheTimestamps[cacheKey];
    if (cachedTime != null && DateTime.now().difference(cachedTime) < _cacheExpiry) {
      return _cache[cacheKey];
    }
    
    try {
      final authToken = token ?? await _getAuthToken();
      final headers = <String, String>{
        'Content-Type': 'application/json',
      };
      
      if (authToken != null) {
        headers['Authorization'] = 'Bearer $authToken';
      }
      
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        // Cache the result
        _cache[cacheKey] = result;
        _cacheTimestamps[cacheKey] = DateTime.now();
        return result;
      } else {
        print('MongoDB GET error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('MongoDB GET exception: $e');
      return null;
    }
  }
  
  Future<Map<String, dynamic>?> post(String endpoint, Map<String, dynamic> data, {String? token}) async {
    try {
      final authToken = token ?? await _getAuthToken();
      final headers = <String, String>{
        'Content-Type': 'application/json',
      };
      
      if (authToken != null) {
        headers['Authorization'] = 'Bearer $authToken';
      }
      
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: json.encode(data),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Clear cache after successful POST since data has changed
        clearCache();
        return json.decode(response.body);
      } else {
        print('MongoDB POST error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('MongoDB POST exception: $e');
      return null;
    }
  }
  
  Future<Map<String, dynamic>?> put(String endpoint, Map<String, dynamic> data, {String? token}) async {
    try {
      final authToken = token ?? await _getAuthToken();
      final headers = <String, String>{
        'Content-Type': 'application/json',
      };
      
      if (authToken != null) {
        headers['Authorization'] = 'Bearer $authToken';
      }
      
      final response = await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: json.encode(data),
      );
      
      if (response.statusCode == 200) {
        // Clear cache after successful PUT since data has changed
        clearCache();
        return json.decode(response.body);
      } else {
        print('MongoDB PUT error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('MongoDB PUT exception: $e');
      return null;
    }
  }
  
  Future<bool> delete(String endpoint, {String? token}) async {
    try {
      final authToken = token ?? await _getAuthToken();
      final headers = <String, String>{
        'Content-Type': 'application/json',
      };
      
      if (authToken != null) {
        headers['Authorization'] = 'Bearer $authToken';
      }
      
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );
      
      final success = response.statusCode == 200 || response.statusCode == 204;
      if (success) {
        // Clear cache after successful DELETE since data has changed
        clearCache();
      }
      return success;
    } catch (e) {
      print('MongoDB DELETE exception: $e');
      return false;
    }
  }
}