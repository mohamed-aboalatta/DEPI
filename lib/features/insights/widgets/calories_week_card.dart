import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';

class CaloriesWeekCard extends StatelessWidget {
  const CaloriesWeekCard({super.key});

  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _values = [0.78, 0.82, 0.70, 0.88, 0.72, 0.80, 0.55];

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Calories this week', style: AppTextStyles.black14w600),
              Text('Oct 28 – Nov 3', style: AppTextStyles.grey10w400),
            ],
          ),
          const HeightSpace(10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('1,783', style: AppTextStyles.black26w700),
              const WidthSpace(6),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('kcal / day on average',
                    style: AppTextStyles.grey11w400),
              ),
              const Spacer(),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.colorE8F8EF,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Goal 2,000 kcal',
                    style: AppTextStyles.color00A54C11w500),
              ),
            ],
          ),
          const HeightSpace(14),
          SizedBox(
            height: 112,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(_days.length, (i) {
                final isToday = i == _days.length - 1;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        width: 16,
                        height: 90 * _values[i],
                        decoration: BoxDecoration(
                          color: isToday
                              ? AppColors.greenColor
                              : AppColors.colorC9EFDD,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const HeightSpace(6),
                      Text(_days[i], style: AppTextStyles.grey10w400),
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