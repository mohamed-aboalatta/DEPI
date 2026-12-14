import '../../meals/domain/meal.dart';
import 'nutrition_info.dart';

/// Pure nutrition formulas and time-series helpers.
abstract final class NutritionCalculator {
  /// Formula: sum every nutrient across the provided entries.
  static NutritionInfo sum(List<NutritionInfo> values) {
    var total = NutritionInfo.zero;
    for (final value in values) {
      total = total + value;
    }
    return total;
  }

  /// Formula: multiply every nutrient by a scale factor.
  static NutritionInfo scale(NutritionInfo info, double factor) =>
      info * factor;

  /// Formula: divide total nutrition by servings; serving count must be positive.
  static NutritionInfo perServing(NutritionInfo total, int servings) {
    if (servings <= 0) {
      throw ArgumentError.value(servings, 'servings', 'Must be positive');
    }
    return scale(total, 1 / servings);
  }

  /// Formula: calories from macros = protein×4 + carbs×4 + fat×9.
  static double caloriesFromMacros(
    double proteinG,
    double carbsG,
    double fatG,
  ) => proteinG * 4 + carbsG * 4 + fatG * 9;

  /// Formula: estimate calories from macro grams and compare within tolerance.
  static bool isCaloriesConsistent(
    NutritionInfo info, {
    double tolerance = 0.15,
  }) {
    final estimated = caloriesFromMacros(info.proteinG, info.carbsG, info.fatG);
    if (estimated <= 0) return info.calories <= 0;
    final difference = (info.calories - estimated).abs();
    return difference <= estimated * tolerance;
  }

  /// Formula: percentage of calories attributable to protein, carbs, and fat.
  static Map<String, double> macroPercentages(NutritionInfo info) {
    final proteinCalories = info.proteinG * 4;
    final carbsCalories = info.carbsG * 4;
    final fatCalories = info.fatG * 9;
    final total = proteinCalories + carbsCalories + fatCalories;
    if (total == 0) return {'protein': 0, 'carbs': 0, 'fat': 0};
    return {
      'protein': proteinCalories / total * 100,
      'carbs': carbsCalories / total * 100,
      'fat': fatCalories / total * 100,
    };
  }

  /// Formula: consumed/goal and goal minus consumed; values are never clamped.
  static Map<String, double> goalProgress(double total, double goal) {
    if (goal <= 0) return {'progress': 0, 'remaining': 0};
    return {'progress': total / goal, 'remaining': goal - total};
  }

  /// Formula: sum meal totals whose local day key equals the requested key.
  static NutritionInfo dailyTotals(List<Meal> meals, {String? dayKey}) {
    final key = dayKey ?? DateTime.now().toString().substring(0, 10);
    return sum(
      meals
          .where((meal) => meal.dayKey == key)
          .map((meal) => meal.totals)
          .toList(),
    );
  }

  /// Formula: fill every date in a range with meal totals, including zero days.
  static Map<String, NutritionInfo> weeklySeries(
    List<Meal> meals,
    DateTime start,
    DateTime end,
  ) {
    final result = <String, NutritionInfo>{};
    var day = DateTime(start.year, start.month, start.day);
    final last = DateTime(end.year, end.month, end.day);
    while (!day.isAfter(last)) {
      final key =
          '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      result[key] = dailyTotals(meals, dayKey: key);
      day = day.add(const Duration(days: 1));
    }
    return result;
  }

  /// Formula: daily totals divided by the number of distinct meal days.
  static NutritionInfo averagePerDay(
    List<Meal> meals,
    DateTime start,
    DateTime end,
  ) {
    final series = weeklySeries(meals, start, end);
    final days = series.length;
    if (days == 0) return NutritionInfo.zero;
    return scale(sum(series.values.toList()), 1 / days);
  }

  /// Formula: bounded 1–10 score from fiber, sugar, sodium, and macro balance.
  static int healthScore({required NutritionInfo nutrition}) {
    var score = 5.0;
    score += (nutrition.fiberG / 25 * 2).clamp(0, 2);
    score -= (nutrition.sugarG / 50 * 2).clamp(0, 2);
    score -= (nutrition.sodiumMg / 2300 * 2).clamp(0, 2);
    final macro = macroPercentages(nutrition);
    final proteinBalance = (macro['protein']! - 25).abs();
    score -= (proteinBalance / 25).clamp(0, 1);
    return score.round().clamp(1, 10);
  }

  /// Mifflin-St Jeor: 10×kg + 6.25×cm − 5×age + sex constant.
  static double bmr({
    required double weightKg,
    required double heightCm,
    required int age,
    required String sex,
  }) {
    final constant = sex.toLowerCase() == 'male'
        ? 5
        : sex.toLowerCase() == 'female'
        ? -161
        : -78;
    return 10 * weightKg + 6.25 * heightCm - 5 * age + constant;
  }

  /// Formula: BMR × activity multiplier.
  static double tdee(double bmr, String activityLevel) {
    const factors = {
      'sedentary': 1.2,
      'light': 1.375,
      'moderate': 1.55,
      'very active': 1.725,
      'extra active': 1.9,
    };
    return bmr * (factors[activityLevel.toLowerCase()] ?? 1.2);
  }

  static double suggestCalorieGoal({
    required double weightKg,
    required double heightCm,
    required int age,
    required String sex,
    required String activityLevel,
  }) => tdee(
    bmr(weightKg: weightKg, heightCm: heightCm, age: age, sex: sex),
    activityLevel,
  );
}
