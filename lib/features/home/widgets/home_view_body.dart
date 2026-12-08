import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../core/widgets/spacing_widget.dart';
import '../../../core/widgets/user_profile.dart';
import 'header_home.dart';
import 'recent_meals.dart';
import 'recent_meals_grid.dart';
import 'today_fuel_section.dart';

class HomeViewBody extends StatelessWidget {
  const HomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final authName = FirebaseAuth.instance.currentUser?.displayName;

    return SafeArea(
      bottom: false,
      child: StreamBuilder<DocumentSnapshot>(
        stream: UserProfileStreamService.watchCurrentUserDoc(),
        builder: (context, snapshot) {
          final profile = UserProfileData.fromFirestore(
            snapshot.data,
            authDisplayName: authName,
          );

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeaderHome(userName: profile.name),
                const HeightSpace(16),
                TodayFuelSection(
                  goalCalories: profile.goalCalories.toDouble(),
                  goalProteinG: profile.goalProteinG.toDouble(),
                  goalCarbsG: profile.goalCarbsG.toDouble(),
                  goalFatG: profile.goalFatG.toDouble(),
                ),
                const HeightSpace(12),
                const RecentMeals(),
                const HeightSpace(10),
                const Expanded(child: RecentMealsGrid()),
              ],
            ),
          );
        },
      ),
    );
  }
}