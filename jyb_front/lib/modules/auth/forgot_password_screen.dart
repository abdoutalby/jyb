// modules/auth/forgot_password_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/modules/auth/auth_controller.dart';
import 'package:jyb_app/widgets/jyb_global_app_widgets.dart';
import 'package:jyb_app/core/theme/app_theme.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
      builder: (controller) {
        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back Button
                  IconButton(
                    onPressed: controller.goToLogin,
                    icon: const Icon(Iconsax.arrow_left),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),

                  const JybVerticalSpace(20),

                  // Reset Password Text
                  const JybText(
                    'Reset Password',
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                  const JybVerticalSpace(8),
                  JybText(
                    'Enter your email address and we\'ll send you a link to reset your password',
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),

                  const JybVerticalSpace(40),

                  // Email Field
                  JybTextField(
                    label: 'Email',
                    hint: 'Enter your registered email',
                    controller: controller.emailController,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Iconsax.sms,
                  ),

                  const JybVerticalSpace(32),

                  // Reset Button
                  JybPrimaryButton(
                    text: 'Send Reset Link',
                    onPressed: controller.resetPassword,
                    isLoading: controller.isLoading.value,
                  ),

                  const JybVerticalSpace(20),

                  // Remember Password Link
                  Center(
                    child: GestureDetector(
                      onTap: controller.goToLogin,
                      child: const JybText(
                        'Remember your password? Sign In',
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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