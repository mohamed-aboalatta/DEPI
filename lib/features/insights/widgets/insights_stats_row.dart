import 'package:flutter/material.dart';
import '../../../core/widgets/spacing_widget.dart';
import 'insight_stat_card.dart';

class InsightsStatsRow extends StatelessWidget {
  const InsightsStatsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: InsightStatCard(
            icon: Icons.local_fire_department_rounded,
            title: '5-day streak',
            value: 'Keep it going',
            subtitle: 'One meal at a time.',
          ),
        ),
        WidthSpace(12),
        Expanded(
          child: InsightStatCard(
            icon: Icons.restaurant_rounded,
            title: 'Meals logged',
            value: '21 meals',
            subtitle: 'A week of good habits.',
          ),
        ),
      ],
    );
  }
}