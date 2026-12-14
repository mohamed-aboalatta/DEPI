import '../../meals/domain/meal.dart';
import '../../meals/domain/food_item.dart';
import '../../profile/domain/user_profile.dart';

String buildAnalyzeMealPrompt({
  required String description,
  required UserProfile profile,
  MealType? type,
  List<FoodItem> groundingData = const [],
}) {
  final grounding = groundingData
      .map((item) => '${item.name}: ${item.quantity} ${item.unit}')
      .join(', ');
  return '''
${profile.restrictions.map((value) => value.name).join(',')}
Allergies: ${profile.allergies.join(', ')}
Meal type: ${type?.name ?? 'unspecified'}
Description: $description
Grounding: ${grounding.isEmpty ? 'none' : grounding}
Few-shot example:
Input: "one banana"
Output: {"items":[{"name":"banana","quantity":1,"unit":"medium","calories":105,"proteinG":1.3,"carbsG":27,"fatG":0.4,"fiberG":3.1,"sugarG":14.4,"sodiumMg":1,"confidence":0.9}],"healthScore":8,"advice":"Pair fruit with a protein source.","flags":[]}
Return items, healthScore 1-10, advice <=60 words, and flags.
''';
}
