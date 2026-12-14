import '../../meals/domain/food_item.dart';
import '../../profile/domain/user_profile.dart';

String buildAlternativesPrompt({
  required String snack,
  FoodItem? snackData,
  required UserProfile profile,
}) {
  final restrictions = <String>[];
  for (final item in profile.restrictions) {
    restrictions.add(item.name);
  }
  final forbidden = <String>[];
  for (final item in profile.restrictions) {
    for (final kw in item.forbiddenKeywords) {
      final trimmed = kw.trim();
      if (trimmed.isNotEmpty) {
        forbidden.add(trimmed);
      }
    }
  }
  for (final allergy in profile.allergies) {
    final trimmed = allergy.trim();
    if (trimmed.isNotEmpty) {
      forbidden.add(trimmed);
    }
  }

  final originalNutrition = snackData != null
      ? snackData.nutrition.toMap().toString()
      : 'unknown';
  final restrictionsText =
  restrictions.isEmpty ? 'none' : restrictions.join(', ');
  final forbiddenText = forbidden.isEmpty ? 'none' : forbidden.join(', ');

  return '''
You are a snack-replacement engine inside a wellness app.
The user specifically searched for healthier swaps FOR this exact snack: "$snack".
Every single item in "alternatives" MUST be a direct, relevant swap for "$snack" (matching its texture, craving style, or snack occasion) and MUST explicitly mention "$snack" or why it replaces "$snack" in "whyBetter".
Do NOT return generic snacks unrelated to "$snack".
Original snack: "$snack".
Original nutrition per 100g: $originalNutrition.
Dietary restrictions: $restrictionsText.
Forbidden ingredients or substrings: $forbiddenText.
Never include any forbidden ingredient or allergen.
All text MUST be in English.
Return ONLY valid JSON matching this exact schema with no markdown and no prose outside JSON:
{"alternatives":[{"name":"Air-popped plain popcorn","whyBetter":"Replaces buttered $snack with far less fat and oil while keeping the same light crunch.","prepTip":"Pop kernels with hot air or a few drops of oil and add herbs.","nutritionPer100g":{"calories":387,"proteinG":12.9,"carbsG":77.8,"fatG":4.5,"fiberG":14.5,"sugarG":0.9,"sodiumMg":8}}]}
Return 5 direct swaps for "$snack" inside "alternatives".
''';
}