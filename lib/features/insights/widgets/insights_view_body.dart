import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';
import '../../../core/widgets/user_profile.dart';
import 'calories_week_card.dart';
import 'insights_header.dart';
import 'insights_stats_row.dart';
import 'nutrient_balance_card.dart';
import 'period_toggle.dart';

class InsightsViewBody extends StatefulWidget {
  const InsightsViewBody({super.key});

  @override
  State<InsightsViewBody> createState() => _InsightsViewBodyState();
}

class _InsightsViewBodyState extends State<InsightsViewBody> {
  bool _isMonth = false;

  static const _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  Stream<QuerySnapshot> _mealsStream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final collection = FirebaseFirestore.instance.collection('meals');

    if (uid != null && uid.isNotEmpty) {
      return collection.where('userId', isEqualTo: uid).snapshots();
    }

    return collection.snapshots();
  }

  DateTime _dayOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _formatShortDate(DateTime d) => '${_shortMonths[d.month - 1]} ${d.day}';

  int _calculateStreak(Set<DateTime> activeDays, DateTime today) {
    DateTime cursor = today;
    if (!activeDays.contains(cursor)) {
      final yesterday = today.subtract(const Duration(days: 1));
      if (!activeDays.contains(yesterday)) {
        return 0;
      }
      cursor = yesterday;
    }

    int streak = 0;
    while (activeDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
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
          final goalCalories = profile.goalCalories;

          return StreamBuilder<QuerySnapshot>(
            stream: _mealsStream(),
            builder: (context, snapshot) {
              final now = DateTime.now();
              final today = _dayOnly(now);

              final Map<DateTime, double> kcalByDay = {};
              final Set<DateTime> activeDays = {};

              double todayProtein = 0;
              double todayCarbs = 0;
              double todayFat = 0;

              if (snapshot.hasData) {
                for (final doc in snapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>?;
                  if (data == null) continue;

                  final ts = data['createdAt'] as Timestamp?;
                  if (ts == null) continue;

                  final dt = ts.toDate();
                  final day = _dayOnly(dt);
                  final kcal =
                      (data['totalCalories'] as num?)?.toDouble() ?? 0;

                  kcalByDay[day] = (kcalByDay[day] ?? 0) + kcal;
                  activeDays.add(day);

                  if (_isSameDay(day, today)) {
                    todayProtein +=
                        (data['totalProteinG'] as num?)?.toDouble() ?? 0;
                    todayCarbs +=
                        (data['totalCarbsG'] as num?)?.toDouble() ?? 0;
                    todayFat += (data['totalFatG'] as num?)?.toDouble() ?? 0;
                  }
                }
              }

              final streakDays = _calculateStreak(activeDays, today);

              final int windowDays = _isMonth ? 30 : 7;
              final DateTime startDay =
              today.subtract(Duration(days: windowDays - 1));

              int periodMealsCount = 0;
              double periodTotalKcal = 0;

              if (snapshot.hasData) {
                for (final doc in snapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>?;
                  if (data == null) continue;
                  final ts = data['createdAt'] as Timestamp?;
                  if (ts == null) continue;
                  final day = _dayOnly(ts.toDate());
                  if (!day.isBefore(startDay) && !day.isAfter(today)) {
                    periodMealsCount++;
                    periodTotalKcal +=
                        (data['totalCalories'] as num?)?.toDouble() ?? 0;
                  }
                }
              }

              final int avgKcal = (periodTotalKcal / windowDays).round();

              final List<String> chartLabels = [];
              final List<double> chartValues = [];

              if (!_isMonth) {
                for (int i = 0; i < 7; i++) {
                  final day = startDay.add(Duration(days: i));
                  final weekdayIndex = (day.weekday - 1).clamp(0, 6);
                  chartLabels.add(_weekdayLetters[weekdayIndex]);
                  final dayKcal = kcalByDay[day] ?? 0;
                  chartValues.add(goalCalories > 0 ? dayKcal / goalCalories : 0);
                }
              } else {
                const buckets = 7;
                final bucketSize = (30 / buckets).ceil();
                for (int b = 0; b < buckets; b++) {
                  final bStart = startDay.add(Duration(days: b * bucketSize));
                  final bEnd = b == buckets - 1
                      ? today
                      : bStart.add(Duration(days: bucketSize - 1));

                  double sum = 0;
                  int daysInBucket = 0;
                  DateTime cur = bStart;
                  while (!cur.isAfter(bEnd)) {
                    sum += kcalByDay[cur] ?? 0;
                    daysInBucket++;
                    cur = cur.add(const Duration(days: 1));
                  }

                  final bucketAvg = daysInBucket > 0 ? sum / daysInBucket : 0;
                  chartLabels.add('W${b + 1}');
                  chartValues.add(
                    goalCalories > 0 ? bucketAvg / goalCalories : 0,
                  );
                }
              }

              final dateRangeText =
                  '${_formatShortDate(startDay)} – ${_formatShortDate(today)}';

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const InsightsHeader(),
                    const HeightSpace(16),
                    PeriodToggle(
                      isMonth: _isMonth,
                      onChanged: (val) => setState(() => _isMonth = val),
                    ),
                    const HeightSpace(12),
                    if (snapshot.connectionState == ConnectionState.waiting &&
                        !snapshot.hasData)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (snapshot.hasError)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Could not load insights: ${snapshot.error}',
                          style: AppTextStyles.grey12w400,
                        ),
                      )
                    else ...[
                        CaloriesWeekCard(
                          title: _isMonth
                              ? 'Calories this month'
                              : 'Calories this week',
                          dateRangeText: dateRangeText,
                          averageKcal: avgKcal,
                          goalKcal: goalCalories,
                          labels: chartLabels,
                          normalizedValues: chartValues,
                        ),
                        const HeightSpace(12),
                        InsightsStatsRow(
                          streakDays: streakDays,
                          mealsCount: periodMealsCount,
                          periodLabel: _isMonth ? 'A month' : 'A week',
                        ),
                        const HeightSpace(12),
                        NutrientBalanceCard(
                          proteinGrams: todayProtein.round(),
                          proteinGoal: profile.goalProteinG,
                          carbsGrams: todayCarbs.round(),
                          carbsGoal: profile.goalCarbsG,
                          fatsGrams: todayFat.round(),
                          fatsGoal: profile.goalFatG,
                        ),
                      ],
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