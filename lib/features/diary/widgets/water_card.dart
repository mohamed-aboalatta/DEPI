import 'package:flutter/material.dart';

import '../../../../../core/widgets/spacing_widget.dart';
import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';

class WaterCard extends StatelessWidget {
  const WaterCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.colorE8F8EF,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.water_drop_outlined,
              size: 20, color: AppColors.color00A54C),
          const WidthSpace(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Water', style: AppTextStyles.black12w500),
                Text('4 of 8 glasses · 1,000 ml',
                    style: AppTextStyles.grey10w400),
              ],
            ),
          ),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child:
            Icon(Icons.add, size: 16, color: AppColors.blackColor),
          ),
        ],
      ),
    );
  }
}