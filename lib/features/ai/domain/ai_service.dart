import '../../discover/domain/snack_alternative.dart';
import '../../meals/domain/food_item.dart';
import '../../meals/domain/meal.dart';
import '../../profile/domain/user_profile.dart';
import '../../recipes/domain/recipe.dart';
import 'ai_models.dart';

abstract interface class AiService {
  Future<MealAnalysis> analyzeMeal({
    required String description,
    required UserProfile profile,
    MealType? type,
    List<FoodItem> groundingData = const [],
  });

  Future<List<Recipe>> generateRecipes(
    RecipeRequest request,
    UserProfile profile,
  );

  Future<List<SnackAlternative>> findHealthyAlternatives({
    required String snack,
    FoodItem? snackData,
    required UserProfile profile,
  });

  Future<String> dailyInsight({
    required List<Meal> recentMeals,
    required UserProfile profile,
  });
}
