import 'package:dio/dio.dart';

class AuthApi {
  final Dio _dio;
  final String baseUrl;

  AuthApi({Dio? dio, String? baseUrl})
      : _dio = dio ?? Dio(),
        baseUrl = baseUrl ?? const String.fromEnvironment('AUTH_BASE_URL', defaultValue: '');

  bool get isConfigured => baseUrl.isNotEmpty;

  Future<Map<String, dynamic>?> login({required String email, required String password}) async {
    if (!isConfigured) return null;
    final res = await _dio.post('$baseUrl/auth/login', data: {
      'email': email,
      'password': password,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>?> register({required String email, required String password, required String name}) async {
    if (!isConfigured) return null;
    final res = await _dio.post('$baseUrl/auth/register', data: {
      'email': email,
      'password': password,
      'name': name,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>?> oauth({required String provider, required String idToken}) async {
    if (!isConfigured) return null;
    final res = await _dio.post('$baseUrl/auth/oauth', data: {
      'provider': provider,
      'idToken': idToken,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<bool> resetPassword({required String username, required String newPassword}) async {
    if (!isConfigured) return false;
    try {
      final res = await _dio.post('$baseUrl/auth/reset-password', data: {
        'username': username,
        'newPassword': newPassword,
      });
      return res.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
