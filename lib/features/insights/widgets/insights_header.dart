import 'package:flutter/material.dart';

import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';

class InsightsHeader extends StatelessWidget {
  const InsightsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your insights', style: AppTextStyles.black24w700),
        const HeightSpace(4),
        Text('Small habits. Meaningful progress.',
            style: AppTextStyles.grey12w400),
      ],
    );
  }
}