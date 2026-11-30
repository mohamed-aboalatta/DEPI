import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';

class ProfileUserCard extends StatelessWidget {
  const ProfileUserCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.colorE8F8EF,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Alex', style: AppTextStyles.black20w700),
                const HeightSpace(4),
                Text('Your goals. Your pace.\nA little healthier every day.',
                    style: AppTextStyles.grey11w400),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.edit_outlined,
                    size: 12, color: AppColors.blackColor),
                const WidthSpace(4),
                Text('Edit', style: AppTextStyles.black11w600),
              ],
            ),
          ),
        ],
      ),
    );
  }
}