import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';

class NutrientBalanceCard extends StatelessWidget {
  const NutrientBalanceCard({super.key});

  @override
  Widget build(BuildContext context) {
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
            'A little more protein will help you reach your goal.',
            style: AppTextStyles.grey10w400,
          ),
          const HeightSpace(12),
          _NutrientRow('Protein', '68 / 100 g', 0.68, AppColors.greenColor),
          const HeightSpace(10),
          _NutrientRow('Carbs', '142 / 250 g', 0.57, AppColors.greenColor),
          const HeightSpace(10),
          _NutrientRow('Fats', '42 / 65 g', 0.65, AppColors.colorFFA000),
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
