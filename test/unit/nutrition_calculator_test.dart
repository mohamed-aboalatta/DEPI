import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_vision/features/meals/domain/meal.dart';
import 'package:nutri_vision/features/nutrition/domain/nutrition_calculator.dart';
import 'package:nutri_vision/features/nutrition/domain/nutrition_info.dart';

void main() {
  group('NutritionCalculator', () {
    test('sum handles empty, single, and many values', () {
      expect(NutritionCalculator.sum([]), NutritionInfo.zero);
      const one = NutritionInfo(calories: 100, proteinG: 10);
      expect(NutritionCalculator.sum([one]), one);
      expect(
        NutritionCalculator.sum([one, one]),
        const NutritionInfo(calories: 200, proteinG: 20),
      );
    });

    test('scale supports expected factors', () {
      const one = NutritionInfo(calories: 100, proteinG: 10);
      expect(NutritionCalculator.scale(one, 0), NutritionInfo.zero);
      expect(
        NutritionCalculator.scale(one, 0.5),
        const NutritionInfo(calories: 50, proteinG: 5),
      );
      expect(
        NutritionCalculator.scale(one, 2.5),
        const NutritionInfo(calories: 250, proteinG: 25),
      );
    });

    test('perServing validates servings', () {
      const total = NutritionInfo(calories: 500, proteinG: 30);
      expect(
        NutritionCalculator.perServing(total, 2),
        const NutritionInfo(calories: 250, proteinG: 15),
      );
      expect(
        () => NutritionCalculator.perServing(total, 0),
        throwsArgumentError,
      );
    });

    test('macro calorie formula and consistency', () {
      expect(
        NutritionCalculator.caloriesFromMacros(10, 20, 5),
        closeTo(165, 0.001),
      );
      expect(
        NutritionCalculator.isCaloriesConsistent(
          const NutritionInfo(calories: 165, proteinG: 10, carbsG: 20, fatG: 5),
        ),
        isTrue,
      );
      expect(
        NutritionCalculator.isCaloriesConsistent(
          const NutritionInfo(calories: 500, proteinG: 10, carbsG: 20, fatG: 5),
        ),
        isFalse,
      );
    });

    test('macro percentages sum to 100 and zero is safe', () {
      final result = NutritionCalculator.macroPercentages(
        const NutritionInfo(proteinG: 10, carbsG: 20, fatG: 5),
      );
      expect(result.values.reduce((a, b) => a + b), closeTo(100, 0.01));
      expect(NutritionCalculator.macroPercentages(NutritionInfo.zero), {
        'protein': 0.0,
        'carbs': 0.0,
        'fat': 0.0,
      });
    });

    test('goal progress handles under, exact, over, and zero goal', () {
      expect(NutritionCalculator.goalProgress(500, 1000), {
        'progress': 0.5,
        'remaining': 500.0,
      });
      expect(NutritionCalculator.goalProgress(1000, 1000)['progress'], 1);
      expect(NutritionCalculator.goalProgress(1200, 1000)['progress'], 1.2);
      expect(NutritionCalculator.goalProgress(100, 0), {
        'progress': 0.0,
        'remaining': 0.0,
      });
    });

    test('bmr and tdee use Mifflin-St Jeor', () {
      // 72 kg, 175 cm, age 30, male: 720 + 1093.75 - 150 + 5 = 1668.75.
      expect(
        NutritionCalculator.bmr(
          weightKg: 72,
          heightCm: 175,
          age: 30,
          sex: 'male',
        ),
        closeTo(1668.75, 0.001),
      );
      expect(
        NutritionCalculator.tdee(1668.75, 'moderate'),
        closeTo(2586.5625, 0.001),
      );
    });

    test('weekly series fills missing days', () {
      final start = DateTime(2026, 1, 1);
      final end = DateTime(2026, 1, 3);
      final meal = Meal(
        id: '1',
        description: 'Lunch',
        mealType: MealType.lunch,
        loggedAt: start,
        dayKey: '2026-01-02',
        items: const [],
        totals: const NutritionInfo(calories: 500),
        healthScore: 7,
        aiAdvice: '',
        updatedAt: start,
      );
      final series = NutritionCalculator.weeklySeries([meal], start, end);
      expect(series.keys.length, 3);
      expect(series['2026-01-01']?.calories, 0);
      expect(series['2026-01-02']?.calories, 500);
      expect(series['2026-01-03']?.calories, 0);
    });

    test('daily totals and average per day are deterministic', () {
      final now = DateTime(2026, 1, 1);
      final first = Meal(
        id: '1',
        description: 'Breakfast',
        mealType: MealType.breakfast,
        loggedAt: now,
        dayKey: '2026-01-01',
        items: const [],
        totals: const NutritionInfo(calories: 400),
        healthScore: 7,
        aiAdvice: '',
        updatedAt: now,
      );
      final second = Meal(
        id: '2',
        description: 'Lunch',
        mealType: MealType.lunch,
        loggedAt: now,
        dayKey: '2026-01-01',
        items: const [],
        totals: const NutritionInfo(calories: 600),
        healthScore: 7,
        aiAdvice: '',
        updatedAt: now,
      );
      expect(
        NutritionCalculator.dailyTotals([
          first,
          second,
        ], dayKey: '2026-01-01').calories,
        1000,
      );
      expect(
        NutritionCalculator.averagePerDay([first, second], now, now).calories,
        1000,
      );
    });

    test('health score is bounded and reacts to sugar', () {
      final lowSugar = NutritionCalculator.healthScore(
        nutrition: const NutritionInfo(fiberG: 20, sugarG: 5, sodiumMg: 300),
      );
      final highSugar = NutritionCalculator.healthScore(
        nutrition: const NutritionInfo(fiberG: 20, sugarG: 80, sodiumMg: 300),
      );
      expect(lowSugar, greaterThanOrEqualTo(1));
      expect(lowSugar, lessThanOrEqualTo(10));
      expect(highSugar, lessThan(lowSugar));
    });

    test('female bmr and suggested calorie goal', () {
      // 65 kg, 165 cm, age 29, female: 650 + 1031.25 - 145 - 161 = 1375.25.
      expect(
        NutritionCalculator.bmr(
          weightKg: 65,
          heightCm: 165,
          age: 29,
          sex: 'female',
        ),
        closeTo(1375.25, 0.001),
      );
      expect(
        NutritionCalculator.suggestCalorieGoal(
          weightKg: 65,
          heightCm: 165,
          age: 29,
          sex: 'female',
          activityLevel: 'light',
        ),
        closeTo(1890.96875, 0.001),
      );
    });
  });
}
