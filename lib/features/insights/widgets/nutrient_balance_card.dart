import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';

class NutrientBalanceCard extends StatelessWidget {
  final int proteinGrams;
  final int proteinGoal;
  final int carbsGrams;
  final int carbsGoal;
  final int fatsGrams;
  final int fatsGoal;

  const NutrientBalanceCard({
    super.key,
    required this.proteinGrams,
    this.proteinGoal = 100,
    required this.carbsGrams,
    this.carbsGoal = 250,
    required this.fatsGrams,
    this.fatsGoal = 65,
  });

  String _tipText() {
    if (proteinGrams == 0 && carbsGrams == 0 && fatsGrams == 0) {
      return 'Log a meal today to track your nutrient balance.';
    }

    final proteinRatio = proteinGoal > 0 ? proteinGrams / proteinGoal : 1.0;
    final carbsRatio = carbsGoal > 0 ? carbsGrams / carbsGoal : 1.0;
    final fatsRatio = fatsGoal > 0 ? fatsGrams / fatsGoal : 1.0;

    if (proteinRatio < carbsRatio && proteinRatio < fatsRatio && proteinRatio < 1.0) {
      return 'A little more protein will help you reach your goal.';
    }
    if (carbsRatio < proteinRatio && carbsRatio < fatsRatio && carbsRatio < 1.0) {
      return 'A bit more carbs can help fuel your day.';
    }
    if (fatsRatio < proteinRatio && fatsRatio < carbsRatio && fatsRatio < 1.0) {
      return 'Healthy fats are still below today’s target.';
    }
    return 'Your macro balance is right on track today.';
  }

  @override
  Widget build(BuildContext context) {
    final proteinVal =
    proteinGoal > 0 ? (proteinGrams / proteinGoal).clamp(0.0, 1.0) : 0.0;
    final carbsVal =
    carbsGoal > 0 ? (carbsGrams / carbsGoal).clamp(0.0, 1.0) : 0.0;
    final fatsVal =
    fatsGoal > 0 ? (fatsGrams / fatsGoal).clamp(0.0, 1.0) : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.colorDDE7E2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Today's nutrient balance", style: AppTextStyles.black14w600),
          const HeightSpace(2),
          Text(
            _tipText(),
            style: AppTextStyles.grey10w400,
          ),
          const HeightSpace(12),
          _NutrientRow(
            'Protein',
            '$proteinGrams / $proteinGoal g',
            proteinVal,
            AppColors.greenColor,
          ),
          const HeightSpace(10),
          _NutrientRow(
            'Carbs',
            '$carbsGrams / $carbsGoal g',
            carbsVal,
            AppColors.greenColor,
          ),
          const HeightSpace(10),
          _NutrientRow(
            'Fats',
            '$fatsGrams / $fatsGoal g',
            fatsVal,
            AppColors.colorFFA000,
          ),
        ],
      ),
    );
  }
}

class _NutrientRow extends StatelessWidget {
  final String label;
  final String text;
  final double value;
  final Color color;

  const _NutrientRow(this.label, this.text, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          child: Text(label, style: AppTextStyles.grey11w400),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 5,
              backgroundColor: AppColors.colorE8F8EF,
              color: color,
            ),
          ),
        ),
        const WidthSpace(10),
        Text(text, style: AppTextStyles.black11w600),
      ],
    );
  }
}