import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A health score badge from 1 (red) to 10 (green).
class HealthScoreBadge extends StatelessWidget {
  const HealthScoreBadge({required this.score, super.key});

  final int score;

  @override
  Widget build(BuildContext context) {
    final normalized = score.clamp(1, 10);
    final color = normalized <= 4
        ? AppColors.healthRed
        : normalized <= 7
        ? AppColors.healthAmber
        : AppColors.healthGreen;
    return Semantics(
      label: 'Health score $score out of 10',
      child: Container(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Text(
          '$score',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
