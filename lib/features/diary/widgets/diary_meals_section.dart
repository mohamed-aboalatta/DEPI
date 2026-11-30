import 'package:flutter/material.dart';
import '../../../../../core/widgets/spacing_widget.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../home/models/recent_meals.dart';
import 'diary_meal_tile.dart';

class DiaryMealsSection extends StatelessWidget {
  const DiaryMealsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Your meals', style: AppTextStyles.black16w700),
            Text('+ Add food', style: AppTextStyles.color00A54C12w500),
          ],
        ),
        const HeightSpace(12),
        for (final meal in recentMeals) ...[
          DiaryMealTile(meal: meal),
          const HeightSpace(8),
        ],
      ],
    );
  }
}