import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';

class ScanDisclaimer extends StatelessWidget {
  const ScanDisclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.colorE8F8EF,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded,
              size: 16, color: AppColors.color00A54C),
          const WidthSpace(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Estimates, not exact values.',
                    style: AppTextStyles.black11w600),
                const HeightSpace(2),
                Text(
                  'Review the portion size before adding your meal to the diary.',
                  style: AppTextStyles.grey10w400,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}