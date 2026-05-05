import 'package:get/get.dart';
import 'package:jyb_app/modules/cart/cart_controller.dart';
import 'package:jyb_app/modules/home/home_controller.dart';
import 'package:jyb_app/modules/auth/auth_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(CartController(), permanent: true);
    Get.lazyPut(() => AuthController(), fenix: true);
    // Home controller can be lazy since it's only for CUSTOMER home
  }
}
