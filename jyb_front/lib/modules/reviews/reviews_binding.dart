import 'package:get/get.dart';
import 'package:jyb_app/modules/reviews/reviews_controller.dart';

class ReviewsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReviewsController>(() => ReviewsController(
      restaurantId: Get.arguments?['restaurantId'],
      driverId: Get.arguments?['driverId'],
    ));
  }
}
