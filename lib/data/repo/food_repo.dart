import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:calfit/data/api/open_food_facts_client.dart';
import 'package:calfit/data/dao/food_product_dao.dart';
import 'package:calfit/core/mongodb_config.dart';
import 'package:calfit/data/models/models.dart';

final foodRepositoryProvider = Provider<FoodRepository>((ref) {
  return FoodRepository(ref, OpenFoodFactsClient());
});

class FoodRepository {
  final Ref _ref;
  final OpenFoodFactsClient _off;
  FoodRepository(this._ref, this._off);

  Future<FoodProduct?> getProduct(String barcode) async {
    final mongoClient = _ref.read(mongoDBProvider);
    final dao = FoodProductDao(mongoClient);
    final cached = await dao.getByBarcode(barcode);
    if (cached != null && _isFresh(cached.lastUpdated)) {
      return cached;
    }
    final remote = await _off.fetchByBarcode(barcode);
    if (remote == null) return cached;
    final normalized = _normalize(barcode, remote);
    await dao.upsert(normalized);
    return normalized;
  }

  Future<List<FoodProduct>> searchLocal(String query) async {
    final mongoClient = _ref.read(mongoDBProvider);
    final dao = FoodProductDao(mongoClient);
    return dao.searchByName(query);
  }

  bool _isFresh(DateTime lastUpdated) {
    final now = DateTime.now();
    return now.difference(lastUpdated).inDays < 30;
  }

  FoodProduct _normalize(String barcode, Map<String, dynamic> p) {
    String name = (p['product_name'] ?? p['generic_name'] ?? 'Unknown').toString();
    String? brand;
    final brands = p['brands']?.toString();
    if (brands != null && brands.isNotEmpty) {
      brand = brands.split(',').first.trim();
    }

    double? calories;
    final nutriments = p['nutriments'] as Map<String, dynamic>?;
    if (nutriments != null) {
      final kcalPer100g = nutriments['energy-kcal_100g'] ?? nutriments['energy-kcal'];
      if (kcalPer100g is num) calories = kcalPer100g.toDouble();
    }

    double? protein = (nutriments?['proteins_100g'] as num?)?.toDouble();
    double? carbs = (nutriments?['carbohydrates_100g'] as num?)?.toDouble();
    double? fat = (nutriments?['fat_100g'] as num?)?.toDouble();

    String? servingText = p['serving_size']?.toString();

    return FoodProduct(
      barcode: barcode,
      name: name,
      brand: brand,
      servingSizeText: servingText,
      servingQty: 100,
      caloriesPerServing: calories,
      proteinG: protein,
      carbsG: carbs,
      fatG: fat,
      jsonRaw: p.toString(),
      lastUpdated: DateTime.now(),
    );
  }
}
