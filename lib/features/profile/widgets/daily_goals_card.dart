import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';

class DailyGoalsCard extends StatelessWidget {
  const DailyGoalsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.colorDDE7E2),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Daily goals', style: AppTextStyles.black14w600),
              Text('Edit goals', style: AppTextStyles.color00A54C12w500),
            ],
          ),
          const HeightSpace(10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('2,000', style: AppTextStyles.black26w700),
              const WidthSpace(6),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('kcal / day', style: AppTextStyles.grey11w400),
              ),
            ],
          ),
          const HeightSpace(12),
          Divider(height: 1, color: AppColors.colorDDE7E2),
          const HeightSpace(12),
          const Row(
            children: [
              Expanded(child: _Goal('Protein', '100 g')),
              Expanded(child: _Goal('Carbs', '250 g')),
              Expanded(child: _Goal('Fats', '65 g')),
            ],
          ),
        ],
      ),
    );
  }
}

class _Goal extends StatelessWidget {
  final String label;
  final String value;
  const _Goal(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.grey10w400),
        const HeightSpace(2),
        Text(value, style: AppTextStyles.black14w600),
      ],
    );
  }
}