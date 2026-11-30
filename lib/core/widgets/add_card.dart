import 'package:flutter/material.dart';

import '../styling/app_colors.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool isTinted;
  final double borderRadius;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.isTinted = false,
    this.borderRadius = 20,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final fillColor = isTinted ? AppColors.colorE8F8EF : AppColors.whiteColor;
    final borderColor = isTinted
        ? const Color.fromRGBO(24, 184, 88, 0.15)
        : AppColors.colorDDE7E2;

    final cardBody = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: borderColor),
      ),
      child: child,
    );

    if (onTap == null) {
      return Material(
        color: fillColor,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: cardBody,
      );
    }

    return Material(
      color: fillColor,
      shape: RoundedRectangleBorder(borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: cardBody,
      ),
    );
  }
}