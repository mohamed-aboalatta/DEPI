import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';

class HeaderHome extends StatelessWidget {
  const HeaderHome({super.key});
  @override
  Widget build(BuildContext context) {
    return   Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  'TUESDAY, NOVEMBER 3',
                  style: AppTextStyles.grey10w400
              ),
              const SizedBox(height: 4),
              Text(
                  'Looking good, Alex',
                  style: AppTextStyles.black26w700
              ),
            ],
          ),
        ),
        CircleAvatar(
          backgroundColor: AppColors.whiteColor,
          child: Icon(
            Icons.notifications_none_rounded,
            color: AppColors.blackColor,
          ),
        ),
      ],
    );
  }
}
