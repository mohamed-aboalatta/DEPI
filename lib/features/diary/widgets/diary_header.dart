import 'package:flutter/material.dart';

import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';

class DiaryHeader extends StatelessWidget {
  const DiaryHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Food diary', style: AppTextStyles.black24w700),
        const HeightSpace(4),
        Text('Every meal, a little more clear.',
            style: AppTextStyles.grey12w400),
      ],
    );
  }
}