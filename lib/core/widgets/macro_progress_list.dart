import 'package:flutter/material.dart';

import '../styling/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final IconData? icon;

  const StatusBadge({super.key, required this.label, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.colorE8F8EF,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: AppColors.color00A54C),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.color00A54C,
            ),
          ),
        ],
      ),
    );
  }
}
