import 'dart:io';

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
          .whereType<Map>()
          .map((e) => FoodNutritionItem.fromJson(Map<String, dynamic>.from(e)))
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

  FoodAnalyzerService({required this.webhookUrl, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 40),
              sendTimeout: const Duration(seconds: 60),
              receiveTimeout: const Duration(seconds: 150),
            ),
          );

  Future<FoodNutritionResult> analyzeImage(String imagePath) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw Exception(
        'Image file not found. Please capture or select a photo.',
      );
    }

    final fileName = imagePath.split(Platform.pathSeparator).last;

    final formData = FormData.fromMap({
      'data': await MultipartFile.fromFile(imagePath, filename: fileName),
    });

    try {
      final response = await _dio.post(
        webhookUrl,
        data: formData,
        options: Options(responseType: ResponseType.json),
      );

      if (response.data is Map<String, dynamic>) {
        return FoodNutritionResult.fromJson(
          response.data as Map<String, dynamic>,
        );
      }

      if (response.data is List && (response.data as List).isNotEmpty) {
        final first = (response.data as List).first;
        if (first is Map<String, dynamic>) {
          return FoodNutritionResult.fromJson(first);
        }
      }

      throw Exception('Unexpected response format from analyzer.');
    } on DioException catch (e) {
      switch (e.type) {
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          throw Exception(
            'Analysis took too long and timed out. Please try again.',
          );
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.connectionError:
          throw Exception(
            'Could not reach the analysis server. Check your internet connection.',
          );
        case DioExceptionType.badResponse:
          throw Exception(
            'Server returned an error (${e.response?.statusCode ?? 'unknown'}).',
          );
        default:
          throw Exception(e.message ?? 'Failed to analyze the meal image.');
      }
    }
  }
}
