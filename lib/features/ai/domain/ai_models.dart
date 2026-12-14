import '../../meals/domain/meal.dart';
import '../../nutrition/domain/nutrition_info.dart';

class MealAnalysis {
  const MealAnalysis({
    required this.items,
    required this.healthScore,
    required this.advice,
    required this.flags,
    this.imageBase64,
  });

  final List items;
  final int healthScore;
  final String advice;
  final List flags;
  final String? imageBase64;

  NutritionInfo get totals {
    var total = NutritionInfo.zero;
    for (final item in items) {
      if (item is Object) {
        try {
          total = total + (item as dynamic).nutrition;
        } on Object {
          // Ignore malformed item in totals calculation.
        }
      }
    }
    return total;
  }
}

class RecipeRequest {
  const RecipeRequest({
    this.ingredients = const [],
    this.cuisine = 'Any',
    this.mealType = MealType.dinner,
    this.maxMinutes = 45,
    this.servings = 2,
    this.maxCaloriesPerServing,
  });

  final List ingredients;
  final String cuisine;
  final MealType mealType;
  final int maxMinutes;
  final int servings;
  final double? maxCaloriesPerServing;
}