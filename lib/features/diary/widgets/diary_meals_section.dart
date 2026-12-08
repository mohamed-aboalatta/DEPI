import 'package:flutter/material.dart';

import '../../../../../core/widgets/spacing_widget.dart';
import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../home/widgets/meal_item.dart';
import 'diary_meal_tile.dart';

class DiaryMealsSection extends StatelessWidget {
  final List<MealItem> meals;
  final VoidCallback? onAddFood;

  const DiaryMealsSection({
    super.key,
    required this.meals,
    this.onAddFood,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Your meals', style: AppTextStyles.black16w700),
            InkWell(
              onTap: onAddFood,
              child: Text('+ Add food', style: AppTextStyles.color00A54C12w500),
            ),
          ],
        ),
        const HeightSpace(12),
        if (meals.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.colorDDE7E2),
            ),
            child: Text(
              'No meals logged for this day yet.',
              textAlign: TextAlign.center,
              style: AppTextStyles.grey12w400,
            ),
          )
        else
          for (final meal in meals) ...[
            DiaryMealTile(meal: meal),
            const HeightSpace(8),
          ],
      ],
    );
  }
}