import 'package:flutter/material.dart';

import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your profile', style: AppTextStyles.black24w700),
        const HeightSpace(4),
        Text('Make your journey your own.', style: AppTextStyles.grey12w400),
      ],
    );
  }
}