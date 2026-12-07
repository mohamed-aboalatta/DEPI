import 'package:flutter/material.dart';

import '../../../../../core/widgets/spacing_widget.dart';
import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';

class DiarySummaryCard extends StatelessWidget {
  final int consumedKcal;
  final int goalKcal;
  final int proteinGrams;
  final int carbsGrams;
  final int fatsGrams;

  const DiarySummaryCard({
    super.key,
    this.consumedKcal = 1240,
    this.goalKcal = 2000,
    this.proteinGrams = 68,
    this.carbsGrams = 142,
    this.fatsGrams = 42,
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
    final remaining = goalKcal - consumedKcal;
    final progress = goalKcal > 0 ? (consumedKcal / goalKcal).clamp(0.0, 1.0) : 0.0;
    final remainingLabel = remaining >= 0
        ? '${_formatNumber(remaining)} left'
        : '${_formatNumber(remaining.abs())} over';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.colorDDE7E2),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatNumber(consumedKcal),
                style: AppTextStyles.black26w700,
              ),
              const WidthSpace(6),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('kcal logged', style: AppTextStyles.grey11w400),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  remainingLabel,
                  style: AppTextStyles.color00A54C12w500,
                ),
              ),
            ],
          ),
          const HeightSpace(10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.colorE8F8EF,
              color: AppColors.greenColor,
            ),
          ),
          const HeightSpace(12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Stat('Protein', '$proteinGrams g'),
              _Stat('Carbs', '$carbsGrams g'),
              _Stat('Fats', '$fatsGrams g'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: '$label ',
        style: AppTextStyles.grey11w400,
        children: [TextSpan(text: value, style: AppTextStyles.black11w600)],
      ),
    );
  }
}