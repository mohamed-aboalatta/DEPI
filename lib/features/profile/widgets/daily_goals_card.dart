import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';

class DailyGoalsCard extends StatelessWidget {
  final int goalCalories;
  final int proteinGoal;
  final int carbsGoal;
  final int fatsGoal;
  final VoidCallback onEditTap;

  const DailyGoalsCard({
    super.key,
    required this.goalCalories,
    required this.proteinGoal,
    required this.carbsGoal,
    required this.fatsGoal,
    required this.onEditTap,
  });

  String _formatNumber(int value) {
    final str = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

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
              InkWell(
                onTap: onEditTap,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Text(
                    'Edit goals',
                    style: AppTextStyles.color00A54C12w500,
                  ),
                ),
              ),
            ],
          ),
          const HeightSpace(10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatNumber(goalCalories),
                style: AppTextStyles.black26w700,
              ),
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
          Row(
            children: [
              Expanded(child: _Goal('Protein', '$proteinGoal g')),
              Expanded(child: _Goal('Carbs', '$carbsGoal g')),
              Expanded(child: _Goal('Fats', '$fatsGoal g')),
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