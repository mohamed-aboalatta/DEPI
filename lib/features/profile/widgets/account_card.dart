import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../core/styling/app_colors.dart';
import '../../../core/widgets/cache_helper.dart';
import '../../auth/login/view/login_view.dart';
import 'profile_tile.dart';

class AccountCard extends StatelessWidget {
  const AccountCard({super.key});

  Future<void> _handleSignOut(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      await CacheHelper.deleteToken();

      if (!context.mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginView()),
            (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error in sign out')),
      );
    }
  }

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
      child: Column(
        children: [
          const ProfileTile(
            icon: Icons.lock_outline_rounded,
            title: 'Privacy & data',
          ),
          const ProfileTile(
            icon: Icons.help_outline_rounded,
            title: 'Help & support',
          ),
          ProfileTile(
            icon: Icons.logout_rounded,
            title: 'Sign out',
            showChevron: false,
            onTap: () => _handleSignOut(context),
          ),
        ],
      ),
    );
  }
}