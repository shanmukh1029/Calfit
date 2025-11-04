import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:calfit/core/mongodb_config.dart';

class MongoDBTest {
  static Future<bool> testConnection() async {
    try {
      final response = await http.get(Uri.parse('${MongoDBConfig.baseUrl}/test'));
      
      if (response.statusCode == 200) {
        print('✅ MongoDB backend connection successful!');
        final data = json.decode(response.body);
        print('Backend response: $data');
        return true;
      } else {
        print('❌ MongoDB backend connection failed: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ MongoDB backend connection failed: $e');
      print('Make sure to run "npm run dev" in the backend folder');
      return false;
    }
  }

  static Future<bool> testDatabaseAccess() async {
    try {
      final response = await http.get(Uri.parse('${MongoDBConfig.baseUrl}/food/test'));
      
      if (response.statusCode == 200) {
        print('✅ MongoDB database access successful!');
        final data = json.decode(response.body);
        print('Database query result: $data');
        return true;
      } else {
        print('❌ MongoDB database access failed: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ MongoDB database access failed: $e');
      print('Make sure MongoDB Atlas is running and backend is connected');
      return false;
    }
  }
}

// Keep the old class name for backward compatibility
class SupabaseTest {
  static Future<bool> testConnection() => MongoDBTest.testConnection();
  static Future<bool> testDatabaseAccess() => MongoDBTest.testDatabaseAccess();
}