import '../../meals/domain/food_item.dart';
import '../domain/food_search_result.dart';

abstract interface class NutritionApiService {
  Future<List<FoodSearchResult>> searchFoods(String query, {int limit = 20});
  Future<FoodItem> getFoodDetails(String id);
}
