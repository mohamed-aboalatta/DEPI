import 'package:flutter/material.dart';
import '../../../../../core/widgets/spacing_widget.dart';
import '../../../core/styling/app_text_styles.dart';

class ScanHeader extends StatelessWidget {
  const ScanHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Scan a meal', style: AppTextStyles.black24w700),
        const HeightSpace(4),
        Text('Snap a photo. Get a little insight.',
            style: AppTextStyles.grey12w400),
      ],
    );
  }
}