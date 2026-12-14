import '../../../core/errors/app_exception.dart';
import '../../meals/domain/food_item.dart';
import '../../nutrition/domain/nutrition_info.dart';
import '../domain/food_search_result.dart';

double parseNumber(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

NutritionInfo mapUsdaNutrients(List<Object?> nutrients) {
  final values = <String, double>{};
  for (final raw in nutrients) {
    if (raw is Map) {
      final number = raw['number']?.toString();
      final amount = parseNumber(
        raw['amount'] ?? raw['value'] ?? raw['quantity'],
      );
      if (number != null) {
        values[number] = amount;
      }
    }
  }
  return NutritionInfo(
    calories: values['208'] ?? 0,
    proteinG: values['203'] ?? 0,
    carbsG: values['205'] ?? 0,
    fatG: values['204'] ?? 0,
    fiberG: values['291'] ?? 0,
    sugarG: values['269'] ?? 0,
    sodiumMg: values['307'] ?? 0,
  );
}

class UsdaMapper {
  List<FoodSearchResult> search(Map<String, Object?> payload) {
    final foods = payload['foods'];
    if (foods is! List) {
      throw const ParseException('USDA search data is unusable.');
    }
    return foods.whereType<Map<Object?, Object?>>().map((raw) {
      final map = Map<String, Object?>.from(raw);
      final id = map['fdcId']?.toString();
      if (id == null) throw const ParseException('USDA item has no ID.');
      return FoodSearchResult(
        id: id,
        name: map['description'] as String? ?? '',
        brand: map['brandOwner'] as String?,
        source: FoodSource.usda,
      );
    }).toList();
  }

  FoodItem details(Map<String, Object?> payload) {
    final rawNutrients = payload['foodNutrients'];
    if (rawNutrients is! List) {
      throw const ParseException('USDA nutrient data is unusable.');
    }
    return FoodItem(
      name: payload['description'] as String? ?? '',
      quantity: 100,
      unit: 'g',
      nutrition: mapUsdaNutrients(rawNutrients),
      source: FoodSource.usda,
    );
  }
}
