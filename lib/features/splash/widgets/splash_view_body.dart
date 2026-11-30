import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';

class SplashViewBody extends StatelessWidget {
  const SplashViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 74),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const HeightSpace(90),
          CircleAvatar(
            radius: 120,
            backgroundColor: AppColors.whiteColor,
            child: Image.asset('assets/images/nturvision.png'),
          ),
          const HeightSpace(30),
          Text(
            'NutriVision',
            style: AppTextStyles.black40w700,
            textAlign: TextAlign.center,
          ),
          const HeightSpace(20),
          Text(
            'Smarter nutrition. Healthier you.',
            style: AppTextStyles.black18w400,
          ),
        ],
      ),
    );
  }
}
