// modules/splash/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/modules/splash/splash_controller.dart';
import 'package:jyb_app/widgets/jyb_global_app_widgets.dart';
import 'package:jyb_app/core/theme/app_theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller
    Get.put(SplashController());

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Logo
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Iconsax.shop,
                size: 60,
                color: AppTheme.primaryColor,
              ),
            ),

            const JybVerticalSpace(32),

            // App Name
            const JybText(
              'JYB Food Delivery',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),

            const JybVerticalSpace(8),

            // Tagline
            const JybText(
              'Delicious food delivered to your door',
              fontSize: 14,
              color: Colors.white70,
            ),

            const JybVerticalSpace(60),

            // Loading Indicator
            const JybLoadingIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}