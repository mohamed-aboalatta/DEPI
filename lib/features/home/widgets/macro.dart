import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';

class MacroProgressBar extends StatelessWidget {
  final String label;
  final String text;
  final double value;
  final Color color;

  const MacroProgressBar({
    super.key,
    required this.label,
    required this.text,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  label,
                  style:AppTextStyles.grey11w400
              ),
              Text(
                  text,
                  style: AppTextStyles.black11w600
              ),
            ],
          ),
          const SizedBox(height: 3),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 4,
              backgroundColor: AppColors.colorE8F8EF,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}