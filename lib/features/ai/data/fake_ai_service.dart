import 'package:uuid/uuid.dart';

import '../../discover/domain/snack_alternative.dart';
import '../../meals/domain/food_item.dart';
import '../../meals/domain/meal.dart';
import '../../nutrition/domain/nutrition_calculator.dart';
import '../../nutrition/domain/nutrition_info.dart';
import '../../profile/domain/user_profile.dart';
import '../../recipes/domain/recipe.dart';
import '../domain/ai_models.dart';
import '../domain/ai_service.dart';

/// Deterministic realistic AI implementation for demo, offline, and tests.
class FakeAiService implements AiService {
  FakeAiService({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  @override
  Future<MealAnalysis> analyzeMeal({
    required String description,
    required UserProfile profile,
    MealType? type,
    List<FoodItem> groundingData = const [],
  }) async {
    final items = groundingData.isNotEmpty
        ? groundingData
        : [
            FoodItem(
              name: description.length > 30
                  ? description.substring(0, 30)
                  : description,
              quantity: 1,
              unit: 'serving',
              nutrition: const NutritionInfo(
                calories: 420,
                proteinG: 18,
                carbsG: 58,
                fatG: 14,
                fiberG: 7,
                sugarG: 12,
                sodiumMg: 480,
              ),
              source: FoodSource.aiEstimate,
            ),
          ];
    final total = items.fold(
      NutritionInfo.zero,
      (value, item) => value + item.nutrition,
    );
    return MealAnalysis(
      items: items,
      healthScore: NutritionCalculator.healthScore(nutrition: total),
      advice:
          'Balance this meal with colorful vegetables and a plain protein source.',
      flags: const [],
    );
  }

  @override
  Future<List<Recipe>> generateRecipes(
    RecipeRequest request,
    UserProfile profile,
  ) async {
    final vegan = profile.restrictions.any(
      (restriction) => restriction.name == 'vegan',
    );
    final ingredient = vegan ? 'chickpeas' : 'beans';
    return List.generate(3, (index) {
      final servings = request.servings > 0 ? request.servings : 1;
      return Recipe(
        id: _uuid.v4(),
        title:
            '${['Mediterranean', 'Herby', 'Crispy'][index]} $ingredient bowl',
        description: 'A restriction-aware bowl with simple ingredients.',
        ingredients: [
          RecipeIngredient(name: ingredient, quantity: 200, unit: 'g'),
          const RecipeIngredient(name: 'brown rice', quantity: 150, unit: 'g'),
          const RecipeIngredient(name: 'tomato', quantity: 100, unit: 'g'),
        ],
        steps: const [
          'Cook the grains according to package directions.',
          'Warm the chickpeas or beans with herbs.',
          'Combine and serve.',
        ],
        prepMinutes: 10,
        cookMinutes: 20 + index * 5,
        servings: servings,
        nutritionPerServing: const NutritionInfo(
          calories: 390,
          proteinG: 18,
          carbsG: 62,
          fatG: 8,
          fiberG: 12,
          sugarG: 6,
          sodiumMg: 320,
        ),
        tags: const ['plant-based', 'high-fiber'],
        createdAt: DateTime.now(),
      );
    });
  }

  @override
  Future<List<SnackAlternative>> findHealthyAlternatives({
    required String snack,
    FoodItem? snackData,
    required UserProfile profile,
  }) async {
    const alternatives = [
      (
        'Air-popped popcorn',
        'Lower in fat and easy to portion.',
        'Use 30 g kernels',
      ),
      ('Roasted chickpeas', 'High in fiber and protein.', 'Roast with herbs'),
      (
        'Baked sweet-potato wedges',
        'More fiber and lower sodium.',
        'Bake at 220 C',
      ),
      (
        'Apple slices with seed butter',
        'Natural sweetness plus protein.',
        'Use sunflower butter',
      ),
      (
        'Unsalted edamame',
        'Protein-rich and filling.',
        'Steam and sprinkle lemon',
      ),
    ];
    return alternatives.map((entry) {
      return SnackAlternative(
        originalName: snack,
        name: entry.$1,
        whyBetter: entry.$2,
        nutritionPer100g: const NutritionInfo(
          calories: 220,
          proteinG: 8,
          carbsG: 34,
          fatG: 5,
          fiberG: 7,
          sugarG: 4,
          sodiumMg: 120,
        ),
        prepTip: entry.$3,
      );
    }).toList();
  }

  @override
  Future<String> dailyInsight({
    required List<Meal> recentMeals,
    required UserProfile profile,
  }) async =>
      'Your recent logs provide a useful pattern to review. Add a fruit or vegetable at one meal today.';
}
