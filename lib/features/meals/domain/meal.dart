import 'package:equatable/equatable.dart';

import '../../../core/utils/timestamp_mapper.dart';
import '../../nutrition/domain/nutrition_info.dart';
import 'food_item.dart';

enum MealType { breakfast, lunch, dinner, snack }

/// A meal log persisted in local storage.
class Meal extends Equatable {
  const Meal({
    required this.id,
    required this.description,
    required this.mealType,
    required this.loggedAt,
    required this.dayKey,
    required this.items,
    required this.totals,
    required this.healthScore,
    required this.aiAdvice,
    required this.updatedAt,
    this.imageBase64,
  });

  final String id;
  final String description;
  final MealType mealType;
  final DateTime loggedAt;
  final String dayKey;
  final List items;
  final NutritionInfo totals;
  final int healthScore;
  final String aiAdvice;
  final DateTime updatedAt;
  final String? imageBase64;

  Meal copyWith({
    String? id,
    String? description,
    MealType? mealType,
    DateTime? loggedAt,
    String? dayKey,
    List? items,
    NutritionInfo? totals,
    int? healthScore,
    String? aiAdvice,
    DateTime? updatedAt,
    String? imageBase64,
  }) => Meal(
    id: id ?? this.id,
    description: description ?? this.description,
    mealType: mealType ?? this.mealType,
    loggedAt: loggedAt ?? this.loggedAt,
    dayKey: dayKey ?? this.dayKey,
    items: items ?? this.items,
    totals: totals ?? this.totals,
    healthScore: healthScore ?? this.healthScore,
    aiAdvice: aiAdvice ?? this.aiAdvice,
    updatedAt: updatedAt ?? this.updatedAt,
    imageBase64: imageBase64 ?? this.imageBase64,
  );

  Map toMap() => {
    'description': description,
    'mealType': mealType.name,
    'loggedAt': dateTimeToMap(loggedAt),
    'dayKey': dayKey,
    'items': items.map((item) {
      if (item is FoodItem) return item.toMap();
      if (item is Map) return Map.from(item);
      return {};
    }).toList(),
    'totals': totals.toMap(),
    'healthScore': healthScore,
    'aiAdvice': aiAdvice,
    'updatedAt': dateTimeToMap(updatedAt),
    'imageBase64': imageBase64,
  };

  factory Meal.fromMap(String id, Map map) {
    final rawItems = map['items'];
    final parsedItems = [];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) {
          parsedItems.add(FoodItem.fromMap(Map.from(item)));
        }
      }
    }

    final rawScore = map['healthScore'];
    final parsedScore = rawScore is num ? rawScore.toInt() : 5;
    final rawImage = map['imageBase64'];
    final cleanImage = rawImage is String && rawImage.trim().isNotEmpty
        ? rawImage.trim()
        : null;

    return Meal(
      id: id,
      description: map['description'] as String? ?? '',
      mealType: MealType.values.firstWhere(
            (value) => value.name == map['mealType'],
        orElse: () => MealType.snack,
      ),
      loggedAt: dateTimeFromMap(map['loggedAt']),
      dayKey: map['dayKey'] as String? ?? '',
      items: parsedItems,
      totals: NutritionInfo.fromMap(
        map['totals'] is Map ? Map.from(map['totals']) : null,
      ),
      healthScore: parsedScore,
      aiAdvice: map['aiAdvice'] as String? ?? '',
      updatedAt: dateTimeFromMap(map['updatedAt']),
      imageBase64: cleanImage,
    );
  }

  @override
  List get props => [
    id,
    description,
    mealType,
    loggedAt,
    dayKey,
    items,
    totals,
    healthScore,
    aiAdvice,
    updatedAt,
    imageBase64,
  ];
}