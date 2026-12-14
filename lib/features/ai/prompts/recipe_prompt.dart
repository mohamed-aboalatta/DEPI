import '../../profile/domain/user_profile.dart';
import '../domain/ai_models.dart';

String buildRecipePrompt(RecipeRequest request, UserProfile profile) {
  final forbidden = {
    ...profile.restrictions.expand((value) => value.forbiddenKeywords),
    ...profile.allergies,
  }.where((item) => item.trim().isNotEmpty).join(', ');
  final ingredients = request.ingredients.isEmpty
      ? 'any healthy everyday ingredients'
      : request.ingredients.join(', ');

  return '''
Create 3 healthy recipes in English for ${request.mealType.name}.
Ingredients on hand: $ingredients.
Cuisine: ${request.cuisine}.
Max total minutes: ${request.maxMinutes}.
Servings: ${request.servings}.
Calories cap per serving: ${request.maxCaloriesPerServing ?? 'none'}.
Forbidden ingredients or substrings: ${forbidden.isEmpty ? 'none' : forbidden}.
Never include forbidden ingredients.
Return ONLY valid JSON matching this exact structure with no markdown and no prose outside JSON:
{"recipes":[{"title":"Grilled Chicken & Rice Bowl","description":"Balanced bowl with lean protein and grains.","ingredients":[{"name":"chicken breast","quantity":150,"unit":"g"},{"name":"brown rice","quantity":120,"unit":"g"}],"steps":["Season and grill the chicken.","Serve over cooked rice."],"prepMinutes":10,"cookMinutes":20,"servings":${request.servings},"nutritionPerServing":{"calories":420,"proteinG":34,"carbsG":45,"fatG":10,"fiberG":4,"sugarG":2,"sodiumMg":320},"tags":["high-protein","balanced"]}]}
''';
}