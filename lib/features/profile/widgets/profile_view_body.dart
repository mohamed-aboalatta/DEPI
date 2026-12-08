import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/spacing_widget.dart';
import 'account_card.dart';
import 'daily_goals_card.dart';
import 'preferences_card.dart';
import 'profile_dialogs.dart';
import 'profile_header.dart';
import 'profile_repository.dart';
import 'profile_user_card.dart';

class ProfileViewBody extends StatelessWidget {
  const ProfileViewBody({super.key});

  Future<void> _saveFields(
      BuildContext context,
      ProfileRepository repository,
      Map<String, dynamic> fields,
      ) async {
    if (repository.currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to save changes.')),
      );
      return;
    }

    try {
      await repository.updateUserFields(fields);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save changes: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = ProfileRepository();
    final ref = repository.userDocRef();
    final authName = repository.currentUserDisplayName;

    return SafeArea(
      bottom: false,
      child: StreamBuilder<DocumentSnapshot>(
        stream: ref?.snapshots(),
        builder: (context, snapshot) {
          final data = snapshot.data?.data() as Map<String, dynamic>?;

          final name = (data?['name'] as String?) ??
              (authName != null && authName.isNotEmpty ? authName : 'Alex');
          final goalCalories = (data?['goalCalories'] as num?)?.toInt() ?? 2000;
          final proteinGoal = (data?['goalProteinG'] as num?)?.toInt() ?? 100;
          final carbsGoal = (data?['goalCarbsG'] as num?)?.toInt() ?? 250;
          final fatsGoal = (data?['goalFatG'] as num?)?.toInt() ?? 65;
          final dietary =
              (data?['dietaryPreference'] as String?) ?? 'Balanced';
          final reminders = (data?['remindersEnabled'] as bool?) ?? true;
          final units = (data?['units'] as String?) ?? 'Metric';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ProfileHeader(),
                const HeightSpace(16),
                ProfileUserCard(
                  name: name,
                  onEditTap: () async {
                    final newName =
                    await ProfileDialogs.showEditNameDialog(context, name);
                    if (newName != null && context.mounted) {
                      await _saveFields(context, repository, {'name': newName});
                    }
                  },
                ),
                const HeightSpace(12),
                DailyGoalsCard(
                  goalCalories: goalCalories,
                  proteinGoal: proteinGoal,
                  carbsGoal: carbsGoal,
                  fatsGoal: fatsGoal,
                  onEditTap: () async {
                    final updatedGoals =
                    await ProfileDialogs.showEditGoalsDialog(
                      context,
                      currentKcal: goalCalories,
                      currentProtein: proteinGoal,
                      currentCarbs: carbsGoal,
                      currentFats: fatsGoal,
                    );
                    if (updatedGoals != null && context.mounted) {
                      await _saveFields(context, repository, updatedGoals);
                    }
                  },
                ),
                const HeightSpace(12),
                PreferencesCard(
                  dietaryPreference: dietary,
                  remindersEnabled: reminders,
                  units: units,
                  onDietaryTap: () async {
                    final chosen = await ProfileDialogs.showOptionPicker(
                      context,
                      title: 'Dietary preferences',
                      options: const [
                        'Balanced',
                        'High Protein',
                        'Low Carb',
                        'Vegetarian',
                      ],
                      currentValue: dietary,
                    );
                    if (chosen != null && context.mounted) {
                      await _saveFields(
                        context,
                        repository,
                        {'dietaryPreference': chosen},
                      );
                    }
                  },
                  onRemindersChanged: (val) => _saveFields(
                    context,
                    repository,
                    {'remindersEnabled': val},
                  ),
                  onUnitsTap: () async {
                    final chosen = await ProfileDialogs.showOptionPicker(
                      context,
                      title: 'Units',
                      options: const ['Metric', 'Imperial'],
                      currentValue: units,
                    );
                    if (chosen != null && context.mounted) {
                      await _saveFields(
                        context,
                        repository,
                        {'units': chosen},
                      );
                    }
                  },
                ),
                const HeightSpace(12),
                const AccountCard(),
              ],
            ),
          );
        },
      ),
    );
  }
}