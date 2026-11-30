import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/auth_header.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/primary_button_widget.dart';
import '../../../core/widgets/spacing_widget.dart';

class SignUpViewBody extends StatelessWidget {
  const SignUpViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthHeader(
                title: 'A healthier you starts here.',
                subtitle: 'Create an account. Make room for better habits.',
              ),
              const LabeledField(
                label: 'Full name',
                field: CustomTextField(
                  hintText: 'Your name',
                  prefixIcon: Icons.person_outline,
                ),
              ),
              const LabeledField(
                label: 'Email address',
                field: CustomTextField(
                  hintText: 'you@example.com',
                  prefixIcon: Icons.email_outlined,
                ),
              ),
              const LabeledField(
                label: 'Password',
                field: CustomTextField(
                  hintText: 'Create a password',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                ),
              ),
              const LabeledField(
                label: 'Confirm password',
                field: CustomTextField(
                  hintText: 'Re-enter your password',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                ),
              ),
              const HeightSpace(16),
              PrimaryButtonWidget(
                buttonText: 'Create account',
                postfixIcon: const Icon(Icons.arrow_forward, size: 18),
                onPressed: () {},
              ),
              const HeightSpace(20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: AppTextStyles.grey16w400,
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text(
                      'Log in',
                      style: AppTextStyles.grey16w400.copyWith(
                        color: AppColors.greenColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}