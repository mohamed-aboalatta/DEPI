import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../core/shell/main_shell.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';
import '../../../core/widgets/user_profile.dart';
import '../../home/widgets/meal_item.dart';
import 'date_selector.dart';
import 'diary_header.dart';
import 'diary_meals_section.dart';
import 'diary_summary_card.dart';
import 'water_card.dart';

class DiaryViewBody extends StatefulWidget {
  const DiaryViewBody({super.key});

  @override
  State<DiaryViewBody> createState() => _DiaryViewBodyState();
}

class _DiaryViewBodyState extends State<DiaryViewBody> {
  DateTime _selectedDate = DateTime.now();

  Stream<QuerySnapshot> _mealsStream() {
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

  @override
  Widget build(BuildContext context) {
    final authName = FirebaseAuth.instance.currentUser?.displayName;

    return SafeArea(
      bottom: false,
      child: StreamBuilder<DocumentSnapshot>(
        stream: UserProfileStreamService.watchCurrentUserDoc(),
        builder: (context, profileSnapshot) {
          final profile = UserProfileData.fromFirestore(
            profileSnapshot.data,
            authDisplayName: authName,
          );

          return StreamBuilder<QuerySnapshot>(
            stream: _mealsStream(),
            builder: (context, snapshot) {
              double totalKcal = 0;
              double totalProtein = 0;
              double totalCarbs = 0;
              double totalFat = 0;
              final dayMeals = <MealItem>[];

              if (snapshot.hasData) {
                final docs =
                List<QueryDocumentSnapshot>.from(snapshot.data!.docs);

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

                for (final doc in docs) {
                  final data = doc.data() as Map<String, dynamic>?;
                  if (data == null) continue;

                  final timestamp = data['createdAt'] as Timestamp?;
                  if (timestamp == null) continue;

                  final mealDate = timestamp.toDate();
                  if (!_isSameDay(mealDate, _selectedDate)) continue;

                  dayMeals.add(MealItem.fromFirestore(doc));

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

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const DiaryHeader(),
                    const HeightSpace(16),
                    DateSelector(
                      selectedDate: _selectedDate,
                      onPreviousDay: () {
                        setState(() {
                          _selectedDate = _selectedDate.subtract(
                            const Duration(days: 1),
                          );
                        });
                      },
                      onNextDay: () {
                        setState(() {
                          _selectedDate = _selectedDate.add(
                            const Duration(days: 1),
                          );
                        });
                      },
                    ),
                    const HeightSpace(12),
                    DiarySummaryCard(
                      consumedKcal: totalKcal.round(),
                      goalKcal: profile.goalCalories,
                      proteinGrams: totalProtein.round(),
                      carbsGrams: totalCarbs.round(),
                      fatsGrams: totalFat.round(),
                    ),
                    const HeightSpace(22),
                    if (snapshot.connectionState == ConnectionState.waiting &&
                        !snapshot.hasData)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (snapshot.hasError)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Could not load meals: ${snapshot.error}',
                          style: AppTextStyles.grey12w400,
                        ),
                      )
                    else
                      DiaryMealsSection(
                        meals: dayMeals,
                        onAddFood: () => MainShell.of(context)?.switchTab(2),
                      ),
                    const HeightSpace(12),
                    WaterCard(selectedDate: _selectedDate),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}