import 'package:final_project/features/home/widgets/recent_meals.dart';
import 'package:final_project/features/home/widgets/recent_meals_grid.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/spacing_widget.dart';
import 'header_home.dart';
import 'today_fuel_section.dart';

class HomeViewBody extends StatelessWidget {
  const HomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            HeaderHome(),
            HeightSpace(16),
            TodayFuelSection(),
            HeightSpace(12),
            RecentMeals(),
            HeightSpace(10),
            Expanded(child: RecentMealsGrid()),
          ],
        ),
      ),
    );
  }
}