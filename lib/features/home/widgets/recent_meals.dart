import 'package:flutter/material.dart';

import '../../../../core/shell/main_shell.dart';
import '../../../core/styling/app_text_styles.dart';

class RecentMeals extends StatelessWidget {
  const RecentMeals({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Recent meals', style: AppTextStyles.black20w700),
        InkWell(
          onTap: () => MainShell.of(context)?.switchTab(1),
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              'View diary →',
              style: AppTextStyles.color00A54C11w500,
            ),
          ),
        ),
      ],
    );
  }
}