import 'package:flutter/material.dart';
import '../../../core/widgets/spacing_widget.dart';
import 'account_card.dart';
import 'daily_goals_card.dart';
import 'preferences_card.dart';
import 'profile_header.dart';
import 'profile_user_card.dart';

class ProfileViewBody extends StatelessWidget {
  const ProfileViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeader(),
            HeightSpace(16),
            ProfileUserCard(),
            HeightSpace(12),
            DailyGoalsCard(),
            HeightSpace(12),
            PreferencesCard(),
            HeightSpace(12),
            AccountCard(),
          ],
        ),
      ),
    );
  }
}