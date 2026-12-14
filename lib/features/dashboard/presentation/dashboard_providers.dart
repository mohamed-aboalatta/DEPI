import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_keys.dart';
import '../../meals/domain/meal.dart';
import '../../meals/presentation/meal_providers.dart';
import '../../nutrition/domain/nutrition_calculator.dart';
import '../../nutrition/domain/nutrition_info.dart';

List<Meal> _asMealList(Object? raw) {
  final result = <Meal>[];
  if (raw is Iterable) {
    for (final item in raw) {
      if (item is Meal) {
        result.add(item);
      }
    }
  }
  return result;
}

final todayMealsProvider = mealsForDayProvider(
  DateKeys.forDate(DateTime.now()),
);

final todayTotalsProvider = Provider((ref) {
  final meals = _asMealList(ref.watch(todayMealsProvider).asData?.value);
  return NutritionCalculator.dailyTotals(
    meals,
    dayKey: DateKeys.forDate(DateTime.now()),
  );
});

final weeklySeriesProvider = Provider((ref) {
  final meals = _asMealList(ref.watch(recentMealsProvider(500)).asData?.value);
  final end = DateTime.now();
  final start = end.subtract(const Duration(days: 6));
  return NutritionCalculator.weeklySeries(meals, start, end);
});

final streakProvider = Provider((ref) {
  final meals = _asMealList(ref.watch(recentMealsProvider(500)).asData?.value);
  final keys = <String>{};
  for (final meal in meals) {
    keys.add(meal.dayKey);
  }
  var streak = 0;
  var day = DateTime.now();
  while (keys.contains(DateKeys.forDate(day))) {
    streak++;
    day = day.subtract(const Duration(days: 1));
  }
  return streak;
});