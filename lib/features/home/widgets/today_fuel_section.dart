import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'daily_fuel_card.dart';

class TodayFuelSection extends StatelessWidget {
  final double goalCalories;
  final double goalProteinG;
  final double goalCarbsG;
  final double goalFatG;

  const TodayFuelSection({
    super.key,
    this.goalCalories = 2000,
    this.goalProteinG = 100,
    this.goalCarbsG = 250,
    this.goalFatG = 65,
  });

  Stream<QuerySnapshot> _todayMealsStream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final collection = FirebaseFirestore.instance.collection('meals');

    if (uid != null && uid.isNotEmpty) {
      return collection.where('userId', isEqualTo: uid).snapshots();
    }

    return collection.snapshots();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatNumber(int value) {
    final str = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _todayMealsStream(),
      builder: (context, snapshot) {
        double totalKcal = 0;
        double totalProtein = 0;
        double totalCarbs = 0;
        double totalFat = 0;

        if (snapshot.hasData) {
          final now = DateTime.now();

          for (final doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>?;
            if (data == null) continue;

            final timestamp = data['createdAt'] as Timestamp?;
            if (timestamp == null) continue;

            final mealDate = timestamp.toDate();
            if (!_isSameDay(mealDate, now)) continue;

            final kcal = data['totalCalories'];
            final protein = data['totalProteinG'];
            final carbs = data['totalCarbsG'];
            final fat = data['totalFatG'];

            if (kcal is num) totalKcal += kcal.toDouble();
            if (protein is num) totalProtein += protein.toDouble();
            if (carbs is num) totalCarbs += carbs.toDouble();
            if (fat is num) totalFat += fat.toDouble();
          }
        }

        final consumedInt = totalKcal.round();
        final remainingInt = (goalCalories - totalKcal).round();

        final remainingText = remainingInt >= 0
            ? '${_formatNumber(remainingInt)} kcal left'
            : '${_formatNumber(remainingInt.abs())} kcal over';

        return DailyFuelCard(
          consumedKcalText: _formatNumber(consumedInt),
          goalKcalText: 'of ${_formatNumber(goalCalories.round())} kcal',
          remainingKcalText: remainingText,
          calorieProgress: goalCalories > 0 ? totalKcal / goalCalories : 0,
          proteinText:
          '${totalProtein.round()} / ${goalProteinG.round()} g',
          proteinProgress: goalProteinG > 0 ? totalProtein / goalProteinG : 0,
          carbsText: '${totalCarbs.round()} / ${goalCarbsG.round()} g',
          carbsProgress: goalCarbsG > 0 ? totalCarbs / goalCarbsG : 0,
          fatsText: '${totalFat.round()} / ${goalFatG.round()} g',
          fatsProgress: goalFatG > 0 ? totalFat / goalFatG : 0,
        );
      },
    );
  }
}