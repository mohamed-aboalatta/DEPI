import 'meal.dart';

enum SyncStatus { synced, pending, offline }

abstract interface class MealRepository {
  Stream<List<Meal>> watchMealsForDay(String dayKey);
  Stream<List<Meal>> watchMealsInRange(DateTime start, DateTime end);
  Stream<List<Meal>> watchRecentMeals({int limit = 30});
  Future<Meal?> getMeal(String id);
  Future<void> addMeal(Meal meal);
  Future<void> updateMeal(Meal meal);
  Future<void> deleteMeal(String id);
}
