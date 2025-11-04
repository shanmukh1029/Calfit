import 'package:dio/dio.dart';

class OpenFoodFactsClient {
  final Dio _dio;
  OpenFoodFactsClient([Dio? dio]) : _dio = dio ?? Dio();

  // Returns product map or null if not found
  Future<Map<String, dynamic>?> fetchByBarcode(String barcode) async {
    try {
      final url = 'https://world.openfoodfacts.org/api/v2/product/$barcode';
      final response = await _dio.get(url);
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        if (data['status'] == 1 && data['product'] is Map<String, dynamic>) {
          return data['product'] as Map<String, dynamic>;
        }
      }
      return null;
    } on DioException catch (e) {
      // Handle 404 and other HTTP errors gracefully
      if (e.response?.statusCode == 404) {
        print('Product not found for barcode: $barcode');
        return null;
      }
      print('Error fetching product data: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error fetching product data: $e');
      return null;
    }
  }
}
