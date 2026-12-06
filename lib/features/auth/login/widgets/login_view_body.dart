import 'package:final_project/core/shell/main_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/styling/app_colors.dart';
import '../../../../core/styling/app_text_styles.dart';
import '../../../../core/widgets/auth_header.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/primary_button_widget.dart';
import '../../../../core/widgets/spacing_widget.dart';
import '../../cubit/auth_cubit.dart';
import '../../sign_up/view/sign_up_view.dart';


class LoginViewBody extends StatelessWidget {
  const LoginViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is SignInSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Sign In success",
                style: TextStyle(fontSize: 20),
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => MainShell()),
                  (route) => false
          );
        }
        if (state is SignInFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.msg, style: TextStyle(fontSize: 20)),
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
                    title: 'Good to see you again.',
                    subtitle: 'Your next healthy chapter starts here.',
                  ),
                   LabeledField(
                    label: 'Email address',
                    field: CustomTextField(
                      hintText: 'you@example.com',
                      prefixIcon: Icons.email_outlined,
                      controller: cubit.emailSignInController,
                    ),
                  ),
                   LabeledField(
                    label: 'Password',
                    field: CustomTextField(
                      hintText: 'Enter your password',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      controller: cubit.passwordSignInController,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Forgot password?',
                        style: AppTextStyles.grey16w400.copyWith(
                          color: AppColors.greenColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const HeightSpace(213),

                  state is SignInLoading
                      ? Center(
                    child: CircularProgressIndicator(
                      color: AppColors.greenColor,
                    ),
                  )
                      : PrimaryButtonWidget(
                    buttonText: 'Log in',
                    postfixIcon: const Icon(Icons.arrow_forward, size: 18),
                    onPressed: () {
                      cubit.signIn();
                    },
                  ),
                  const HeightSpace(20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: AppTextStyles.grey16w400,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SignUpView(),
                            ),
                          );
                        },
                        child: Text(
                          'Sign up',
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