// modules/owner/order_details_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jyb_app/data/models/owner_models.dart';

class OrderDetailsController extends GetxController {
  final order = Rx<OwnerOrderModel?>(null);

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      order.value = Get.arguments as OwnerOrderModel;
    }
  }

  void updateOrderStatus(String newStatus) {
    if (order.value != null) {
      final updatedOrder = OwnerOrderModel(
        id: order.value!.id,
        orderNumber: order.value!.orderNumber,
        customerName: order.value!.customerName,
        customerPhone: order.value!.customerPhone,
        deliveryAddress: order.value!.deliveryAddress,
        total: order.value!.total,
        status: newStatus,
        orderTime: order.value!.orderTime,
        estimatedDelivery: order.value!.estimatedDelivery,
        items: order.value!.items,
      );

      order.value = updatedOrder;

      String message = '';
      switch (newStatus) {
        case 'preparing':
          message = 'Order is now being prepared';
          break;
        case 'ready':
          message = 'Order is ready for delivery';
          break;
        case 'delivered':
          message = 'Order has been delivered';
          break;
        case 'cancelled':
          message = 'Order has been cancelled';
          break;
      }

      Get.snackbar(
        'Order Updated',
        message,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  String getStatusText() {
    if (order.value == null) return '';
    switch (order.value!.status) {
      case 'pending':
        return 'Pending';
      case 'preparing':
        return 'Preparing';
      case 'ready':
        return 'Ready';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return order.value!.status;
    }
  }

  Color getStatusColor() {
    if (order.value == null) return Colors.grey;
    switch (order.value!.status) {
      case 'pending':
        return Colors.orange;
      case 'preparing':
        return Colors.blue;
      case 'ready':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void goBack() {
    Get.back();
  }
}