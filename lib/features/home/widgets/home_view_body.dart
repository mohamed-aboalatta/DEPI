import 'package:final_project/features/home/widgets/recent_meals.dart';
import 'package:final_project/features/home/widgets/recent_meals_grid.dart';
import 'package:flutter/material.dart';
import '../../../core/widgets/spacing_widget.dart';
import 'daily_fuel_card.dart';
import 'header_home.dart';

class HomeViewBody extends StatelessWidget {
  const HomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            HeaderHome(),
            HeightSpace(16),
            DailyFuelCard(),
            HeightSpace(10),
            RecentMeals(),
            HeightSpace(10),
            RecentMealsGrid(),
          ],
        ),
      ),
    );
  }
}