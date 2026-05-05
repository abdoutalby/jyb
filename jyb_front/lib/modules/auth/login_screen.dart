// modules/auth/login_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/modules/auth/auth_controller.dart';
import 'package:jyb_app/widgets/jyb_global_app_widgets.dart';
import 'package:jyb_app/core/theme/app_theme.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the controller instance – assumes AuthController is already registered
    final AuthController controller = Get.find<AuthController>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
              IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Iconsax.arrow_left),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const JybVerticalSpace(20),

              // Welcome text
              const JybText(
                'Welcome Back!',
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
              const JybVerticalSpace(8),
              JybText(
                'Sign in to continue enjoying delicious food',
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
              const JybVerticalSpace(40),

              // Email field (still using JybTextField as it's fine)
              JybTextField(
                label: 'Email',
                hint: 'Enter your email',
                controller: controller.emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Iconsax.sms,
              ),
              const JybVerticalSpace(20),

              // Password field – fixed toggle + performance optimized
              Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JybText(
                      'Password',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                    const JybVerticalSpace(8),
                    TextFormField(
                      controller: controller.passwordController,
                      obscureText: !controller.isPasswordVisible.value,
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        prefixIcon: const Icon(Iconsax.lock),
                        suffixIcon: IconButton(
                          icon: Icon(
                            // Show visibility_off when password is visible (to hide it)
                            // Show visibility when password is hidden (to show it)
                            controller.isPasswordVisible.value
                                ? Iconsax.eye_slash
                                : Iconsax.eye,
                          ),
                          onPressed: controller.togglePasswordVisibility,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppTheme.primaryColor,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const JybVerticalSpace(12),

              // Remember Me & Forgot Password row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Only rememberMe checkbox is reactive
                  Obx(
                    () => Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: Checkbox(
                            value: controller.rememberMe.value,
                            onChanged: (value) =>
                                controller.toggleRememberMe(value ?? false),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const JybHorizontalSpace(8),
                        const JybText('Remember Me', fontSize: 14),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: controller.goToForgotPassword,
                    child: const JybText(
                      'Forgot Password?',
                      color: AppTheme.primaryColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const JybVerticalSpace(32),

              // Login button – reactive loading state
              Obx(
                () => JybPrimaryButton(
                  text: 'Sign In',
                  onPressed: controller.login,
                  isLoading: controller.isLoading.value,
                ),
              ),
              const JybVerticalSpace(20),

              // OR divider
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.grey[300])),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: JybText('OR', fontSize: 12),
                  ),
                  Expanded(child: Divider(color: Colors.grey[300])),
                ],
              ),
              const JybVerticalSpace(20),

              // Social login buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Get.snackbar(
                          'Coming Soon',
                          'Google login will be available soon',
                        );
                      },
                      icon: const Icon(Icons.g_mobiledata, color: Colors.red),
                      label: const JybText('Google'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const JybHorizontalSpace(12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Get.snackbar(
                          'Coming Soon',
                          'Facebook login will be available soon',
                        );
                      },
                      icon: const Icon(Icons.facebook, color: Colors.blue),
                      label: const JybText('Facebook'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const JybVerticalSpace(32),

              // Sign up link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  JybText(
                    "Don't have an account? ",
                    color: AppTheme.textSecondary,
                  ),
                  GestureDetector(
                    onTap: controller.goToRegister,
                    child: const JybText(
                      'Sign Up',
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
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
