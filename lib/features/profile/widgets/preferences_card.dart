import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';
import 'profile_tile.dart';

class PreferencesCard extends StatelessWidget {
  final String dietaryPreference;
  final bool remindersEnabled;
  final String units;
  final VoidCallback onDietaryTap;
  final ValueChanged<bool> onRemindersChanged;
  final VoidCallback onUnitsTap;

  const PreferencesCard({
    super.key,
    required this.dietaryPreference,
    required this.remindersEnabled,
    required this.units,
    required this.onDietaryTap,
    required this.onRemindersChanged,
    required this.onUnitsTap,
  });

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
          ProfileTile(
            icon: Icons.restaurant_menu_rounded,
            title: 'Dietary preferences',
            value: dietaryPreference,
            onTap: onDietaryTap,
          ),
          ProfileTile(
            icon: Icons.notifications_none_rounded,
            title: 'Reminders',
            showChevron: false,
            trailing: Switch(
              value: remindersEnabled,
              onChanged: onRemindersChanged,
              activeTrackColor: AppColors.greenColor,
              activeThumbColor: AppColors.whiteColor,
            ),
          ),
          ProfileTile(
            icon: Icons.straighten_rounded,
            title: 'Units',
            value: units,
            onTap: onUnitsTap,
          ),
        ],
      ),
    );
  }
}