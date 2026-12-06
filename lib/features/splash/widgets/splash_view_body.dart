import 'dart:async';

import 'package:final_project/core/shell/main_shell.dart';
import 'package:final_project/features/auth/login/view/login_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';
import '../../../core/widgets/cache_helper.dart';

class SplashViewBody extends StatefulWidget {
  const SplashViewBody({super.key});

  @override
  State<SplashViewBody> createState() => _SplashViewBodyState();
}

class _SplashViewBodyState extends State<SplashViewBody> {
  @override
  void initState() {
    Timer(Duration(seconds: 4), () async {
      final cachedToken = await CacheHelper.readToken();
      final currentUser = FirebaseAuth.instance.currentUser;

      if (!mounted) return;

      if (cachedToken.isNotEmpty && currentUser != null) {
        final freshToken = await currentUser.getIdToken();
        if (freshToken != null) {
          await CacheHelper.saveToken(freshToken);
        }

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainShell()),
        );
      } else {
        await CacheHelper.deleteToken();

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginView()),
        );
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 74),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const HeightSpace(90),
          CircleAvatar(
            radius: 120,
            backgroundColor: AppColors.whiteColor,
            child: Image.asset('assets/images/nturivision.png'),
          ),
          const HeightSpace(30),
          Text(
            'NutriVision',
            style: AppTextStyles.black40w700,
            textAlign: TextAlign.center,
          ),
          const HeightSpace(20),
          Text(
            'Smarter nutrition. Healthier you.',
            style: AppTextStyles.black18w400,
          ),
        ],
      ),
    );
  }
}
