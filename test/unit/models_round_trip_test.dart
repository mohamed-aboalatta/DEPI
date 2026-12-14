import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_vision/features/meals/domain/food_item.dart';
import 'package:nutri_vision/features/meals/domain/meal.dart';
import 'package:nutri_vision/features/nutrition/domain/nutrition_info.dart';
import 'package:nutri_vision/features/profile/domain/dietary_restriction.dart';
import 'package:nutri_vision/features/profile/domain/user_profile.dart';

void main() {
  test('NutritionInfo round trips', () {
    const value = NutritionInfo(
      calories: 200,
      proteinG: 20,
      carbsG: 25,
      fatG: 8,
      fiberG: 5,
      sugarG: 3,
      sodiumMg: 400,
    );
    expect(NutritionInfo.fromMap(value.toMap()), value);
  });

  test('Meal round trips through Timestamp-safe map', () {
    final now = DateTime(2026, 1, 2, 12);
    final meal = Meal(
      id: 'meal-1',
      description: 'Eggs and toast',
      mealType: MealType.breakfast,
      loggedAt: now,
      dayKey: '2026-01-02',
      items: const [
        FoodItem(
          name: 'Egg',
          quantity: 2,
          unit: 'large',
          nutrition: NutritionInfo(calories: 140, proteinG: 12),
          source: FoodSource.manual,
        ),
      ],
      totals: const NutritionInfo(calories: 140, proteinG: 12),
      healthScore: 8,
      aiAdvice: 'Add fruit.',
      updatedAt: now,
    );
    expect(Meal.fromMap(meal.id, meal.toMap()), meal);
  });

  test('UserProfile round trips defaults and restrictions', () {
    final now = DateTime(2026, 1, 2);
    final profile = UserProfile(
      uid: 'u1',
      displayName: 'Sara',
      restrictions: const [DietaryRestriction.vegan],
      allergies: const ['peanuts'],
      calorieGoal: 2100,
      proteinGoalG: 120,
      carbsGoalG: 260,
      fatGoalG: 70,
      age: 21,
      createdAt: now,
    );
    expect(UserProfile.fromMap(profile.toMap()), profile);
  });
}
