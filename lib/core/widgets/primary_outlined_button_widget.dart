import 'package:final_project/core/styling/app_colors.dart';
import 'package:final_project/core/styling/app_text_styles.dart';
import 'package:final_project/core/widgets/spacing_widget.dart';
import 'package:flutter/material.dart';

class PrimaryOutlinedButtonWidget extends StatelessWidget {
  final String buttonText;
  final Icon? prefixIcon;
  final void Function()? onPressed;

  const PrimaryOutlinedButtonWidget({
    super.key,
    required this.buttonText,
    required this.onPressed,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.whiteColor,
        side: BorderSide(color: AppColors.colorDDE7E2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(14),
        ),
        fixedSize: Size(.infinity, 56),
      ),
      child: Row(
        mainAxisAlignment: .center,
        children: [
          prefixIcon ?? SizedBox.shrink(),
          WidthSpace(10),
          Text(buttonText, style: AppTextStyles.black14w600),
        ],
      ),
    );
  }
}
