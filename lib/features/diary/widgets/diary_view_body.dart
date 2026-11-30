import 'package:final_project/features/diary/widgets/water_card.dart';
import 'package:flutter/material.dart';
import '../../../core/widgets/spacing_widget.dart';
import 'date_selector.dart';
import 'diary_header.dart';
import 'diary_meals_section.dart';
import 'diary_summary_card.dart';

class DiaryViewBody extends StatelessWidget {
  const DiaryViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DiaryHeader(),
            HeightSpace(16),
            DateSelector(),
            HeightSpace(12),
            DiarySummaryCard(),
            HeightSpace(22),
            DiaryMealsSection(),
            HeightSpace(12),
            WaterCard(),
          ],
        ),
      ),
    );
  }
}