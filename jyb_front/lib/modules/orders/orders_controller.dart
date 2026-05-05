// modules/orders/orders_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/data/models/order_model.dart';
import 'package:jyb_app/data/models/api_mappers.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import 'package:jyb_app/core/services/api_service.dart';
import 'package:jyb_app/modules/home/home_controller.dart';
import 'package:jyb_app/modules/reviews/add_review_bottom_sheet.dart';

import '../../core/theme/app_theme.dart';

class OrdersController extends GetxController {
  // Orders list
  var orders = <OrderModel>[].obs;
  var filteredOrders = <OrderModel>[].obs;

  // Loading states
  var isLoading = false.obs;
  var isRefreshing = false.obs;

  // Filter
  var selectedFilter = 'All'.obs;

  // Filter options
  var filterOptions = ['All', 'Active', 'Delivered', 'Cancelled'].obs;

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  void loadOrders() async {
    isLoading.value = true;

    try {
      final response = await ApiService.get('/orders/my', query: ApiService.pageable());
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        if (body['success'] == true && body['data'] != null && body['data']['content'] != null) {
          final List content = body['data']['content'];
          final realOrders = content.map(ApiMappers.order).toList();

          orders.value = realOrders;
          applyFilter();
          isLoading.value = false;
          return;
        }
      }
    } catch (e) {
      debugPrint('Error loading orders: $e');
    }

    orders.clear();
    applyFilter();
    isLoading.value = false;
  }

  Future<void> refreshOrders() async {
    isRefreshing.value = true;
    loadOrders();
    isRefreshing.value = false;
  }

  void applyFilter() {
    if (selectedFilter.value == 'All') {
      filteredOrders.value = orders;
    } else if (selectedFilter.value == 'Active') {
      filteredOrders.value = orders
          .where((order) =>
              order.status == 'Preparing' ||
              order.status == 'On The Way' ||
              order.status == 'Pending' ||
              order.status == 'Accepted')
          .toList();
    } else {
      filteredOrders.value = orders
          .where((order) => order.status == selectedFilter.value)
          .toList();
    }
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
    applyFilter();
  }

  void viewOrderDetails(OrderModel order) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        constraints: BoxConstraints(maxHeight: Get.height * 0.85),
        child: Column(
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(order.restaurantImage, width: 60, height: 60, fit: BoxFit.cover),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.restaurantName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(order.orderNumber, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ),
                _buildStatusBadge(order),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Items', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text('${item.quantity}x', style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(width: 12),
                          Expanded(child: Text(item.name)),
                          Text('\$${item.total.toStringAsFixed(2)}'),
                        ],
                      ),
                    )),
                    const Divider(height: 32),
                    _buildPriceRow('Total', '\$${order.total.toStringAsFixed(2)}', isTotal: true),
                    const SizedBox(height: 24),
                    const Text('Delivery Details', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildInfoRow(Iconsax.location, 'Address', order.deliveryAddress),
                    _buildInfoRow(Iconsax.card, 'Payment', order.paymentMethod),
                    if (order.driverName != null) ...[
                      const Divider(height: 32),
                      const Text('Driver Details', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      _buildInfoRow(Iconsax.user, 'Driver Name', order.driverName!),
                      if (order.driverPhone != null)
                        _buildInfoRow(Iconsax.call, 'Driver Phone', order.driverPhone!),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (order.status == 'Delivered')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Get.back();
                    Get.bottomSheet(AddReviewBottomSheet(
                      restaurantId: order.restaurantId,
                      driverId: order.driverId,
                      orderId: order.id,
                      title: order.restaurantName,
                    ));
                  },
                  icon: const Icon(Iconsax.star),
                  label: const Text('Rate your Order'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                ),
              ),
            if (order.status == 'Preparing' || order.status == 'On The Way')
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: Get.back, child: const Text('Track Order'))),
            const SizedBox(height: 8),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildStatusBadge(OrderModel order) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: order.getStatusColor().withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(order.status, style: TextStyle(color: order.getStatusColor(), fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: isTotal ? 18 : 14)),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  void reorder(OrderModel order) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Iconsax.refresh, size: 60, color: Colors.orange),
            const SizedBox(height: 16),
            const Text('Reorder Items?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Add all items from this order to your cart?'),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: Get.back, child: const Text('Cancel'))),
                const SizedBox(width: 16),
                Expanded(child: ElevatedButton(onPressed: () { Get.back(); Get.snackbar('Success', 'Items added to cart'); }, child: const Text('Reorder'))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void cancelOrder(OrderModel order) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Iconsax.warning_2, size: 60, color: Colors.red),
            const SizedBox(height: 16),
            const Text('Cancel Order?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: Get.back, child: const Text('No'))),
                const SizedBox(width: 16),
                Expanded(child: ElevatedButton(onPressed: () async {
                  final res = await ApiService.delete('/orders/${order.id}');
                  if (res.statusCode == 200) { Get.back(); loadOrders(); }
                }, style: ElevatedButton.styleFrom(backgroundColor: Colors.red), child: const Text('Yes, Cancel'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
