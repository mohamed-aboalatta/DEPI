import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';
import 'profile_tile.dart';

class PreferencesCard extends StatelessWidget {
  const PreferencesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.colorDDE7E2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Preferences', style: AppTextStyles.black14w600),
          const HeightSpace(4),
          const ProfileTile(
            icon: Icons.restaurant_menu_rounded,
            title: 'Dietary preferences',
            value: 'Balanced',
          ),
          ProfileTile(
            icon: Icons.notifications_none_rounded,
            title: 'Reminders',
            trailing: Switch(
              value: true,
              onChanged: (_) {},
              activeTrackColor: AppColors.greenColor,
              activeThumbColor: AppColors.whiteColor,
            ),
          ),
          const ProfileTile(
            icon: Icons.straighten_rounded,
            title: 'Units',
            value: 'Metric',
          ),
        ],
      ),
    );
  }
}