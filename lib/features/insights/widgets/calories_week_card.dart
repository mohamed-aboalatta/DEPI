import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';

class CaloriesWeekCard extends StatelessWidget {
  final String title;
  final String dateRangeText;
  final int averageKcal;
  final int goalKcal;
  final List<String> labels;
  final List<double> normalizedValues;

  const CaloriesWeekCard({
    super.key,
    required this.title,
    required this.dateRangeText,
    required this.averageKcal,
    required this.goalKcal,
    required this.labels,
    required this.normalizedValues,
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
    final count = labels.length < normalizedValues.length
        ? labels.length
        : normalizedValues.length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.colorDDE7E2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTextStyles.black14w600),
              Text(dateRangeText, style: AppTextStyles.grey10w400),
            ],
          ),
          const HeightSpace(10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatNumber(averageKcal),
                style: AppTextStyles.black26w700,
              ),
              const WidthSpace(6),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'kcal / day on average',
                  style: AppTextStyles.grey11w400,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.colorE8F8EF,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Goal ${_formatNumber(goalKcal)} kcal',
                  style: AppTextStyles.color00A54C11w500,
                ),
              ),
            ],
          ),
          const HeightSpace(14),
          SizedBox(
            height: 112,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(count, (i) {
                final isLast = i == count - 1;
                final safeVal = normalizedValues[i].clamp(0.0, 1.0);
                final barHeight = safeVal == 0 ? 4.0 : 90.0 * safeVal;

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        width: 16,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: safeVal == 0
                              ? AppColors.colorEDF4F0
                              : (isLast
                              ? AppColors.greenColor
                              : AppColors.colorC9EFDD),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const HeightSpace(6),
                      Text(labels[i], style: AppTextStyles.grey10w400),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}