import 'package:flutter/material.dart';
import '../models/meal_item.dart';
import '../models/recent_meals.dart';
import 'meal.dart';

class RecentMealsGrid extends StatelessWidget {
  final List<MealItem> meals;

  const RecentMealsGrid({
    super.key,
    this.meals = recentMeals,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: meals.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (_, i) => Meal(meal: meals[i]),
    );
  }
}