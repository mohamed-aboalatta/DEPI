import '../../../core/errors/app_exception.dart';
import '../domain/food_search_result.dart';
import 'nutrition_api_service.dart';

/// Combines USDA and Open Food Facts while degrading one API gracefully.
class NutritionLookupRepository {
  NutritionLookupRepository({required this.usda, required this.openFoodFacts});

  final NutritionApiService usda;
  final NutritionApiService openFoodFacts;

  Future<List<FoodSearchResult>> searchFoods(
    String query, {
    int limit = 20,
  }) async {
    final searches = await Future.wait([
      _searchSafely(usda, query, limit),
      _searchSafely(openFoodFacts, query, limit),
    ]);
    final merged = <String, FoodSearchResult>{};
    for (final result in searches.expand((value) => value)) {
      merged.putIfAbsent(result.name.toLowerCase().trim(), () => result);
    }
    return merged.values.take(limit).toList();
  }

  Future<List<FoodSearchResult>> _searchSafely(
    NutritionApiService service,
    String query,
    int limit,
  ) async {
    try {
      return await service.searchFoods(query, limit: limit);
    } on AppException {
      return const [];
    }
  }
}
