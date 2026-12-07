import 'package:dio/dio.dart';

class FoodNutritionItem {
  final String name;
  final double estimatedGrams;
  final double calories;
  final double proteinG;

  FoodNutritionItem({
    required this.name,
    required this.estimatedGrams,
    required this.calories,
    required this.proteinG,
  });

  factory FoodNutritionItem.fromJson(Map<String, dynamic> json) {
    return FoodNutritionItem(
      name: json['name']?.toString() ?? '',
      estimatedGrams: (json['estimated_grams'] as num?)?.toDouble() ?? 0,
      calories: (json['calories'] as num?)?.toDouble() ?? 0,
      proteinG: (json['protein_g'] as num?)?.toDouble() ?? 0,
    );
  }
}

class FoodNutritionResult {
  final bool isFood;
  final String message;
  final String? mealName;
  final List<FoodNutritionItem> items;
  final double totalCalories;
  final double totalProteinG;
  final double totalCarbsG;
  final double totalFatG;
  final String notes;

  FoodNutritionResult({
    required this.isFood,
    required this.message,
    this.mealName,
    required this.items,
    required this.totalCalories,
    required this.totalProteinG,
    required this.totalCarbsG,
    required this.totalFatG,
    required this.notes,
  });

  factory FoodNutritionResult.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List?) ?? [];
    return FoodNutritionResult(
      isFood: json['is_food'] == true,
      message: json['message']?.toString() ?? '',
      mealName: json['meal_name']?.toString(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map((e) => FoodNutritionItem.fromJson(e))
          .toList(),
      totalCalories: (json['total_calories'] as num?)?.toDouble() ?? 0,
      totalProteinG: (json['total_protein_g'] as num?)?.toDouble() ?? 0,
      totalCarbsG: (json['total_carbs_g'] as num?)?.toDouble() ?? 0,
      totalFatG: (json['total_fat_g'] as num?)?.toDouble() ?? 0,
      notes: json['notes']?.toString() ?? '',
    );
  }
}

class FoodAnalyzerService {
  final Dio _dio;
  final String webhookUrl;

  FoodAnalyzerService({
    required this.webhookUrl,
    Dio? dio,
  }) : _dio = dio ??
      Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 25),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

  Future<FoodNutritionResult> analyzeImage(String imagePath) async {
    final formData = FormData.fromMap({
      'data': await MultipartFile.fromFile(
        imagePath,
        filename: imagePath.split('/').last,
      ),
    });

    final response = await _dio.post(
      webhookUrl,
      data: formData,
      options: Options(responseType: ResponseType.json),
    );

    if (response.data is Map<String, dynamic>) {
      return FoodNutritionResult.fromJson(response.data as Map<String, dynamic>);
    }

    throw Exception('Unexpected response format: ${response.data}');
  }
}