import 'package:flutter/material.dart';
import '../../../../../core/widgets/spacing_widget.dart';
import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../home/models/meal_item.dart';

class DiaryMealTile extends StatelessWidget {
  final MealItem meal;
  const DiaryMealTile({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.colorDDE7E2),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              meal.image,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 48,
                height: 48,
                color: AppColors.colorE8F8EF,
                child: Icon(Icons.restaurant_rounded,
                    size: 20, color: AppColors.greenColor),
              ),
            ),
          ),
          const WidthSpace(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.black12w500),
                const HeightSpace(2),
                Text('${meal.type} · ${meal.time}',
                    style: AppTextStyles.grey10w400),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${meal.kcal} kcal', style: AppTextStyles.black11w600),
              const HeightSpace(2),
              Icon(Icons.add, size: 14, color: AppColors.color00A54C),
            ],
          ),
        ],
      ),
    );
  }
}