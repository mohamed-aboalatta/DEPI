import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/primary_button_widget.dart';
import '../../../core/widgets/spacing_widget.dart';

class ScanActions extends StatelessWidget {
  const ScanActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PrimaryButtonWidget(
          buttonText: 'Take a photo',
          prefixIcon: Icon(Icons.camera_alt_outlined,
              size: 18, color: AppColors.blackColor),
          onPressed: () {},
        ),
        const HeightSpace(10),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton.icon(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.whiteColor,
              side: BorderSide(color: AppColors.colorDDE7E2),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            icon: Icon(Icons.photo_library_outlined,
                size: 18, color: AppColors.blackColor),
            label: Text('Choose from gallery',
                style: AppTextStyles.black16w600),
          ),
        ),
      ],
    );
  }
}