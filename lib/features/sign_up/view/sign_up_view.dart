
import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../widgets/sign_up_view_body.dart';

class SignUpView extends StatelessWidget {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body:SignUpViewBody() ,
    );
  }
}
