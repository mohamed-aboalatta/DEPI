import 'package:flutter/material.dart';
import '../../../core/widgets/spacing_widget.dart';
import 'calories_week_card.dart';
import 'insights_header.dart';
import 'insights_stats_row.dart';
import 'nutrient_balance_card.dart';
import 'period_toggle.dart';

class InsightsViewBody extends StatelessWidget {
  const InsightsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InsightsHeader(),
            HeightSpace(16),
            PeriodToggle(),
            HeightSpace(12),
            CaloriesWeekCard(),
            HeightSpace(12),
            InsightsStatsRow(),
            HeightSpace(12),
            NutrientBalanceCard(),
          ],
        ),
      ),
    );
  }
}