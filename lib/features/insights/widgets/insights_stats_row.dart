import 'package:flutter/material.dart';

import '../../../core/widgets/spacing_widget.dart';
import 'insight_stat_card.dart';

class InsightsStatsRow extends StatelessWidget {
  final int streakDays;
  final int mealsCount;
  final String periodLabel;

  const InsightsStatsRow({
    super.key,
    required this.streakDays,
    required this.mealsCount,
    required this.periodLabel,
  });

  String _streakMessage() {
    if (streakDays >= 5) return 'Awesome consistency.';
    if (streakDays > 0) return 'One meal at a time.';
    return 'Log a meal to start.';
  }

  String _mealsSubtitle() {
    if (mealsCount == 0) return 'No meals logged yet.';
    return '$periodLabel of good habits.';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: InsightStatCard(
            icon: Icons.local_fire_department_rounded,
            title: '$streakDays-day streak',
            value: streakDays > 0 ? 'Keep it going' : 'Start today',
            subtitle: _streakMessage(),
          ),
        ),
        const WidthSpace(12),
        Expanded(
          child: InsightStatCard(
            icon: Icons.restaurant_rounded,
            title: 'Meals logged',
            value: '$mealsCount ${mealsCount == 1 ? 'meal' : 'meals'}',
            subtitle: _mealsSubtitle(),
          ),
        ),
      ],
    );
  }
}