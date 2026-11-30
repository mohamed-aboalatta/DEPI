import 'package:final_project/core/styling/app_colors.dart';
import 'package:final_project/core/styling/app_text_styles.dart';
import 'package:final_project/core/widgets/spacing_widget.dart';
import 'package:flutter/material.dart';

class PrimaryButtonWidget extends StatelessWidget {
  final String buttonText;
  final Icon? prefixIcon;
  final Icon? postfixIcon;
  final void Function()? onPressed;

  const PrimaryButtonWidget({
    super.key,
    required this.buttonText,
    required this.onPressed,
    this.prefixIcon,
    this.postfixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.greenColor,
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
          Text(buttonText, style: AppTextStyles.black16w600),
          WidthSpace(10),
          postfixIcon ?? SizedBox.shrink(),
        ],
      ),
    );
  }
}
