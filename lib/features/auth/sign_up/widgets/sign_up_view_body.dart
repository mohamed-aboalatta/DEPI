import 'package:final_project/features/auth/cubit/auth_cubit.dart';
import 'package:final_project/features/auth/login/view/login_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/styling/app_colors.dart';
import '../../../../core/styling/app_text_styles.dart';
import '../../../../core/widgets/auth_header.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/primary_button_widget.dart';
import '../../../../core/widgets/spacing_widget.dart';

class SignUpViewBody extends StatelessWidget {
  const SignUpViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is SignUpSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Sign Up success",
                style: TextStyle(fontSize: 20),
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginView()),
          );
        }
        if (state is SignUpFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.msg, style: const TextStyle(fontSize: 20)),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        final cubit = BlocProvider.of<AuthCubit>(context);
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
                  LabeledField(
                    label: 'Full name',
                    field: CustomTextField(
                      hintText: 'Your name',
                      prefixIcon: Icons.person_outline,
                      controller: cubit.nameSignUpController,
                    ),
                  ),
                  LabeledField(
                    label: 'Email address',
                    field: CustomTextField(
                      hintText: 'you@example.com',
                      prefixIcon: Icons.email_outlined,
                      controller: cubit.emailSignUpController,
                    ),
                  ),
                  LabeledField(
                    label: 'Password',
                    field: CustomTextField(
                      hintText: 'Create a password',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      controller: cubit.passwordSignUpController,
                    ),
                  ),
                  LabeledField(
                    label: 'Confirm password',
                    field: CustomTextField(
                      hintText: 'Re-enter your password',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      controller: cubit.confirmPasswordSignUpController,
                    ),
                  ),
                  const HeightSpace(16),
                  state is SignUpLoading
                      ? Center(
                    child: CircularProgressIndicator(
                      color: AppColors.greenColor,
                    ),
                  )
                      : PrimaryButtonWidget(
                    buttonText: 'Create account',
                    postfixIcon:
                    const Icon(Icons.arrow_forward, size: 18),
                    onPressed: () {
                      cubit.signUp();
                    },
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
      },
    );
  }
}