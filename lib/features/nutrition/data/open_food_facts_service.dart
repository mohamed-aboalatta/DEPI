import 'package:dio/dio.dart';

import '../../../core/errors/app_exception.dart';
import '../../meals/domain/food_item.dart';
import '../../nutrition/domain/nutrition_info.dart';
import '../domain/food_search_result.dart';
import 'nutrition_api_service.dart';
import 'nutrition_mappers.dart';

/// Open Food Facts API implementation.
class OpenFoodFactsService implements NutritionApiService {
  OpenFoodFactsService(this._dio);

  final Dio _dio;

  @override
  Future<List<FoodSearchResult>> searchFoods(
    String query, {
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get<Map<String, Object?>>(
        '/cgi/search.pl',
        queryParameters: {
          'search_simple': 1,
          'json': 1,
          'search_terms': query,
          'page_size': limit,
        },
      );
      final products = response.data?['products'];
      if (products is! List) throw const ParseException();
      return products.whereType<Map<Object?, Object?>>().map((raw) {
        final map = Map<String, Object?>.from(raw);
        final id = map['code']?.toString();
        if (id == null || id.isEmpty) {
          throw const ParseException('Open Food Facts item has no barcode.');
        }
        return FoodSearchResult(
          id: id,
          name: map['product_name'] as String? ?? '',
          brand: map['brands'] as String?,
          imageUrl: map['image_url'] as String?,
          source: FoodSource.openFoodFacts,
        );
      }).toList();
    } on DioException catch (error) {
      throw error.error is AppException
          ? error.error! as AppException
          : const UnknownException();
    }
  }

  @override
  Future<FoodItem> getFoodDetails(String id) async {
    try {
      final response = await _dio.get<Map<String, Object?>>(
        '/api/v2/product/$id',
      );
      final product = response.data?['product'];
      if (product is! Map) throw const ParseException();
      final map = Map<String, Object?>.from(product);
      final nutrients = map['nutriments'];
      if (nutrients is! Map) throw const ParseException();
      final n = Map<String, Object?>.from(nutrients);
      final sodium = parseNumber(n['sodium_100g']) * 1000;
      return FoodItem(
        name: map['product_name'] as String? ?? '',
        quantity: 100,
        unit: 'g',
        nutrition: NutritionInfo(
          calories: parseNumber(n['energy-kcal_100g']),
          proteinG: parseNumber(n['proteins_100g']),
          carbsG: parseNumber(n['carbohydrates_100g']),
          fatG: parseNumber(n['fat_100g']),
          fiberG: parseNumber(n['fiber_100g']),
          sugarG: parseNumber(n['sugars_100g']),
          sodiumMg: sodium,
        ),
        source: FoodSource.openFoodFacts,
      );
    } on DioException catch (error) {
      throw error.error is AppException
          ? error.error! as AppException
          : const UnknownException();
    }
  }
}
