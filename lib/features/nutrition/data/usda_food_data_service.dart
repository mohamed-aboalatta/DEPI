import 'package:dio/dio.dart';

import '../../../core/errors/app_exception.dart';
import '../../meals/domain/food_item.dart';
import '../domain/food_search_result.dart';
import 'nutrition_api_service.dart';
import 'nutrition_mappers.dart';

/// USDA FoodData Central API implementation.
class UsdaFoodDataService implements NutritionApiService {
  UsdaFoodDataService(this._dio);

  final Dio _dio;
  final UsdaMapper _mapper = UsdaMapper();

  @override
  Future<List<FoodSearchResult>> searchFoods(
    String query, {
    int limit = 20,
  }) async {
    try {
      final response = await _dio.post<Map<String, Object?>>(
        '/foods/search',
        data: {'query': query, 'pageSize': limit},
      );
      final data = response.data;
      if (data == null) throw const ParseException();
      return _mapper.search(data);
    } on DioException catch (error) {
      throw error.error is AppException
          ? error.error! as AppException
          : const UnknownException();
    }
  }

  @override
  Future<FoodItem> getFoodDetails(String id) async {
    try {
      final response = await _dio.get<Map<String, Object?>>('/food/$id');
      final data = response.data;
      if (data == null) throw const ParseException();
      return _mapper.details(data);
    } on DioException catch (error) {
      throw error.error is AppException
          ? error.error! as AppException
          : const UnknownException();
    }
  }
}
