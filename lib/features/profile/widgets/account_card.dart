import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import 'profile_tile.dart';

class AccountCard extends StatelessWidget {
  const AccountCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.colorDDE7E2),
      ),
      child: const Column(
        children: [
          ProfileTile(icon: Icons.lock_outline_rounded, title: 'Privacy & data'),
          ProfileTile(icon: Icons.help_outline_rounded, title: 'Help & support'),
          ProfileTile(
            icon: Icons.logout_rounded,
            title: 'Sign out',
            showChevron: false,
          ),
        ],
      ),
    );
  }
}