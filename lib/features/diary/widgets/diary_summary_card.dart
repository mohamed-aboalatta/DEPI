import 'package:flutter/material.dart';

import '../../../../../core/widgets/spacing_widget.dart';
import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';


class DiarySummaryCard extends StatelessWidget {
  const DiarySummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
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
              Text('1,240', style: AppTextStyles.black26w700),
              const WidthSpace(6),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('kcal logged', style: AppTextStyles.grey11w400),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('760 left',
                    style: AppTextStyles.color00A54C12w500),
              ),
            ],
          ),
          const HeightSpace(10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: 0.62,
              minHeight: 6,
              backgroundColor: AppColors.colorE8F8EF,
              color: AppColors.greenColor,
            ),
          ),
          const HeightSpace(12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Stat('Protein', '68 g'),
              _Stat('Carbs', '142 g'),
              _Stat('Fats', '42 g'),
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