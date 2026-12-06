import 'package:final_project/core/widgets/spacing_widget.dart';
import 'package:flutter/material.dart';

import '../styling/app_text_styles.dart';

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthHeader({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Image.asset('assets/images/nturivision.png', width: 38),
            const SizedBox(width: 8),
            Text('NutriVision', style: AppTextStyles.black21w700),
          ],
        ),
        const HeightSpace(8),
        Text(title, style: AppTextStyles.black40w700),
        const HeightSpace(8),
        Text(subtitle, style: AppTextStyles.grey16w400),
        const HeightSpace(59)
      ],

    );
  }
}