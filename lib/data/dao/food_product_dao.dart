import 'package:calfit/data/models/models.dart';
import 'package:calfit/core/mongodb_config.dart';

class FoodProductDao {
  final MongoDBClient mongoClient;
  FoodProductDao(this.mongoClient);

  Future<FoodProduct?> getByBarcode(String barcode) async {
    final response = await mongoClient.get('/food/barcode/$barcode');
    if (response != null && response['product'] != null) {
      return FoodProduct.fromMap(response['product']);
    }
    return null;
  }

  Future<bool> upsert(FoodProduct product) async {
    final response = await mongoClient.post('/food', product.toMap());
    return response != null;
  }

  Future<List<FoodProduct>> searchByName(String query, {int limit = 25}) async {
    final response = await mongoClient.get('/food/search?q=$query&limit=$limit');
    if (response != null && response['products'] != null) {
      return (response['products'] as List)
          .map((product) => FoodProduct.fromMap(product))
          .toList();
    }
    return [];
  }
}
