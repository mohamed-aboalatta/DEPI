import 'package:equatable/equatable.dart';

import '../../../core/utils/timestamp_mapper.dart';
import '../../nutrition/domain/nutrition_info.dart';

class RecipeIngredient extends Equatable {
  const RecipeIngredient({
    required this.name,
    required this.quantity,
    required this.unit,
  });

  final String name;
  final double quantity;
  final String unit;

  RecipeIngredient copyWith({String? name, double? quantity, String? unit}) =>
      RecipeIngredient(
        name: name ?? this.name,
        quantity: quantity ?? this.quantity,
        unit: unit ?? this.unit,
      );

  Map<String, Object?> toMap() => {
    'name': name,
    'quantity': quantity,
    'unit': unit,
  };

  factory RecipeIngredient.fromMap(Map<String, Object?> map) =>
      RecipeIngredient(
        name: map['name'] as String? ?? '',
        quantity: (map['quantity'] as num?)?.toDouble() ?? 0,
        unit: map['unit'] as String? ?? 'g',
      );

  @override
  List<Object?> get props => [name, quantity, unit];
}

/// An AI-generated or user-saved recipe.
class Recipe extends Equatable {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.ingredients,
    required this.steps,
    required this.prepMinutes,
    required this.cookMinutes,
    required this.servings,
    required this.nutritionPerServing,
    required this.tags,
    required this.createdAt,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String description;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;
  final int prepMinutes;
  final int cookMinutes;
  final int servings;
  final NutritionInfo nutritionPerServing;
  final List<String> tags;
  final DateTime createdAt;
  final bool isFavorite;

  Recipe copyWith({
    String? id,
    String? title,
    String? description,
    List<RecipeIngredient>? ingredients,
    List<String>? steps,
    int? prepMinutes,
    int? cookMinutes,
    int? servings,
    NutritionInfo? nutritionPerServing,
    List<String>? tags,
    DateTime? createdAt,
    bool? isFavorite,
  }) => Recipe(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    ingredients: ingredients ?? this.ingredients,
    steps: steps ?? this.steps,
    prepMinutes: prepMinutes ?? this.prepMinutes,
    cookMinutes: cookMinutes ?? this.cookMinutes,
    servings: servings ?? this.servings,
    nutritionPerServing: nutritionPerServing ?? this.nutritionPerServing,
    tags: tags ?? this.tags,
    createdAt: createdAt ?? this.createdAt,
    isFavorite: isFavorite ?? this.isFavorite,
  );

  Map<String, Object?> toMap() => {
    'title': title,
    'description': description,
    'ingredients': ingredients.map((value) => value.toMap()).toList(),
    'steps': steps,
    'prepMinutes': prepMinutes,
    'cookMinutes': cookMinutes,
    'servings': servings,
    'nutritionPerServing': nutritionPerServing.toMap(),
    'tags': tags,
    'createdAt': dateTimeToMap(createdAt),
    'isFavorite': isFavorite,
  };

  factory Recipe.fromMap(String id, Map<String, Object?> map) {
    final rawIngredients = map['ingredients'];
    final ingredients = rawIngredients is List
        ? rawIngredients
              .whereType<Map<Object?, Object?>>()
              .map(
                (item) =>
                    RecipeIngredient.fromMap(Map<String, Object?>.from(item)),
              )
              .toList()
        : <RecipeIngredient>[];
    return Recipe(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      ingredients: ingredients,
      steps: (map['steps'] is List)
          ? (map['steps']! as List).whereType<String>().toList()
          : const [],
      prepMinutes: (map['prepMinutes'] as num?)?.toInt() ?? 0,
      cookMinutes: (map['cookMinutes'] as num?)?.toInt() ?? 0,
      servings: (map['servings'] as num?)?.toInt() ?? 1,
      nutritionPerServing: NutritionInfo.fromMap(
        map['nutritionPerServing'] is Map
            ? Map<String, Object?>.from(map['nutritionPerServing']! as Map)
            : null,
      ),
      tags: (map['tags'] is List)
          ? (map['tags']! as List).whereType<String>().toList()
          : const [],
      createdAt: dateTimeFromMap(map['createdAt']),
      isFavorite: map['isFavorite'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    ingredients,
    steps,
    prepMinutes,
    cookMinutes,
    servings,
    nutritionPerServing,
    tags,
    createdAt,
    isFavorite,
  ];
}
