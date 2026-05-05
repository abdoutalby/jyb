// modules/owner/owner_binding.dart
import 'package:get/get.dart';
import 'owner_controller.dart';

class OwnerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OwnerController>(() => OwnerController());
  }
}