import 'package:flutter/material.dart';

import '../../../core/styling/app_text_styles.dart';

class RecentMeals extends StatelessWidget {
  const RecentMeals({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Recent meals', style: AppTextStyles.black20w700),
        Text('View diary →', style: AppTextStyles.color00A54C11w500),
      ],
    );
  }
}
