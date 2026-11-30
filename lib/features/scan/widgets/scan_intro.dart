import 'package:flutter/material.dart';
import '../../../../../core/widgets/spacing_widget.dart';
import '../../../core/styling/app_text_styles.dart';

class ScanIntro extends StatelessWidget {
  const ScanIntro({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Text('Snap. Scan. Know.', style: AppTextStyles.black20w700),
          const HeightSpace(6),
          Text(
            'See estimated calories and nutrients\nfrom one clear photo of your meal.',
            textAlign: TextAlign.center,
            style: AppTextStyles.grey12w400,
          ),
        ],
      ),
    );
  }
}