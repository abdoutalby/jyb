// modules/splash/splash_controller.dart
import 'package:get/get.dart';
import 'package:jyb_app/core/routes/app_routes.dart';
import 'package:jyb_app/core/services/api_service.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _navigateToNext();
  }

  void _navigateToNext() {
    Future.delayed(const Duration(seconds: 2), () {
      final token = ApiService.token;
      final role = ApiService.role;

      if (token != null && token.isNotEmpty) {
        switch (role) {
          case 'DELIVERY_DRIVER':
            Get.offAllNamed(AppRoutes.driver);
            break;
          case 'RESTAURANT_OWNER':
            Get.offAllNamed(AppRoutes.owner);
            break;
          case 'ADMIN':
          case 'SUPER_ADMIN':
            // Redirect to management dashboard
            Get.offAllNamed(AppRoutes.owner);
            break;
          default:
            Get.offAllNamed(AppRoutes.home);
        }
      } else {
        Get.offAllNamed(AppRoutes.login);
      }
    });
  }
}