import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../models/meal_item.dart';
import 'meal.dart';

class RecentMealsGrid extends StatelessWidget {
  const RecentMealsGrid({super.key});

  Stream<QuerySnapshot> _mealsStream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final collection = FirebaseFirestore.instance.collection('meals');

    if (uid != null && uid.isNotEmpty) {
      return collection.where('userId', isEqualTo: uid).snapshots();
    }

    return collection.snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _mealsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Could not load meals: ${snapshot.error}',
              style: AppTextStyles.grey12w400,
            ),
          );
        }

        final docs = List<QueryDocumentSnapshot>.from(
          snapshot.data?.docs ?? [],
        );

        docs.sort((a, b) {
          final aData = a.data() as Map<String, dynamic>?;
          final bData = b.data() as Map<String, dynamic>?;
          final aTime = aData?['createdAt'] as Timestamp?;
          final bTime = bData?['createdAt'] as Timestamp?;
          if (aTime == null && bTime == null) return 0;
          if (aTime == null) return 1;
          if (bTime == null) return -1;
          return bTime.compareTo(aTime);
        });

        if (docs.isEmpty) {
          return Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.colorDDE7E2),
              ),
              child: Text(
                'No saved meals yet. Scan a meal to see it here.',
                textAlign: TextAlign.center,
                style: AppTextStyles.grey12w400,
              ),
            ),
          );
        }

        final meals = docs.map((doc) => MealItem.fromFirestore(doc)).toList();

        return GridView.builder(
          padding: const EdgeInsets.only(bottom: 16),
          itemCount: meals.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.82,
          ),
          itemBuilder: (_, i) => Meal(meal: meals[i]),
        );
      },
    );
  }
}