import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../widgets/login_view_body.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
    body: LoginViewBody(),
    );
  }
}
