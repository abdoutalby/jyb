import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jyb_app/core/services/api_service.dart';
import 'package:jyb_app/data/models/api_mappers.dart';
import 'package:jyb_app/data/models/driver_models.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import '../../core/theme/app_theme.dart';

class DriverController extends GetxController {
  // Data
  var driver = DriverModel.getMockDriver().obs;
  var deliveries = <DeliveryModel>[].obs;
  var activeDeliveries = <DeliveryModel>[].obs;
  var availableDeliveries = <DeliveryModel>[].obs;
  var completedDeliveries = <DeliveryModel>[].obs;
  var stats = DriverStatsModel.getMockStats().obs;

  // UI State
  var selectedTabIndex = 0.obs;
  void changeTab(int index) {
    selectedTabIndex.value = index;
    if (index == 0) {
      loadData();
    }
  }

  var isLoading = false.obs;
  var isRefreshing = false.obs;

  // Selected delivery for navigation
  var selectedDelivery = Rxn<DeliveryModel>();

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  void loadData() async {
    if (isLoading.value && !isRefreshing.value) return;
    isLoading.value = true;
    try {
      final profileRes = await ApiService.get('/driver/profile');
      if (profileRes.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(profileRes.body);
        final profileData = body['data'] ?? body;
        if (profileData != null && profileData is Map<String, dynamic>) {
          driver.value = ApiMappers.driver(profileData);
          // Update stats observable from driver model
          stats.value = DriverStatsModel(
            todayDeliveries: driver.value.todayDeliveries,
            todayEarnings: driver.value.todayEarnings,
            weeklyDeliveries: driver.value.weeklyDeliveries,
            weeklyEarnings: driver.value.weeklyEarnings,
            averageRating: driver.value.rating,
            totalDeliveries: driver.value.totalDeliveries,
          );
        }
      }

      final ordersRes = await ApiService.get(
        '/driver/orders',
        query: ApiService.pageable(),
      );
      if (ordersRes.statusCode == 200) {
        final body = json.decode(ordersRes.body);
        final content = ApiMappers.pageContent(body['data']);
        final parsedDeliveries = content.map(ApiMappers.delivery).toList();

        deliveries.value = parsedDeliveries;
        filterDeliveries();
      }

      final availableRes = await ApiService.get(
        '/driver/orders/available',
        query: ApiService.pageable(),
      );
      if (availableRes.statusCode == 200) {
        final body = json.decode(availableRes.body);
        final content = ApiMappers.pageContent(body['data']);
        availableDeliveries.value = content.map(ApiMappers.delivery).toList();
      }
    } catch (e) {
      debugPrint('Error loading driver data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshData() async {
    isRefreshing.value = true;
    loadData();
    isRefreshing.value = false;
  }

  void filterDeliveries() {
    activeDeliveries.value = deliveries.where((d) {
      final s = d.status.toString().toUpperCase();
      return s == 'ASSIGNED' ||
          s == 'ACCEPTED' ||
          s == 'PICKED_UP' ||
          s == 'PENDING' ||
          s == 'PREPARING' ||
          s == 'READY' ||
          s == 'CONFIRMED';
    }).toList();
    completedDeliveries.value = deliveries
        .where((d) => d.status.toString().toUpperCase() == 'DELIVERED')
        .toList();
  }

  void toggleAvailability() async {
    final currentDriver = driver.value;
    try {
      final res = await ApiService.patch(
        '/driver/availability?available=${!currentDriver.isAvailable}',
        null,
      );
      if (res.statusCode == 200) {
        final profileData = json.decode(res.body)['data'];
        if (profileData != null) {
          driver.value = ApiMappers.driver(profileData);
        }
        Get.snackbar(
          driver.value.isAvailable ? 'You are Online' : 'You are Offline',
          driver.value.isAvailable
              ? 'You will now receive delivery requests'
              : 'You will not receive new deliveries',
          snackPosition: SnackPosition.TOP,
          backgroundColor: driver.value.isAvailable
              ? AppTheme.successColor
              : Colors.red,
          colorText: Colors.white,
          margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      debugPrint('Error updating availability: $e');
    }
  }

  void acceptDelivery(DeliveryModel delivery) async {
    try {
      final res = await ApiService.post(
        '/driver/orders/${delivery.id}/claim',
        null,
      );
      if (res.statusCode == 200) {
        Get.snackbar(
          'Delivery Accepted 🚗',
          'You have accepted order #${delivery.orderNumber}',
          snackPosition: SnackPosition.TOP,
          backgroundColor: AppTheme.primaryColor,
          colorText: Colors.white,
          margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        );
        loadData();
      } else {
        Get.snackbar(
          'Error',
          'Could not accept delivery. It might have been taken by another driver.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('Error accepting delivery: $e');
    }
  }

  void declineDelivery(DeliveryModel delivery) {
    Get.snackbar(
      'Delivery Declined',
      'You have declined order #${delivery.orderNumber}',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
    );
  }

  void confirmPickup(DeliveryModel delivery) async {
    try {
      final res = await ApiService.patch('/orders/${delivery.id}/status', {
        'status': 'PICKED_UP',
      });
      if (res.statusCode == 200) {
        Get.snackbar(
          'Order Picked Up 📦',
          'You have picked up order #${delivery.orderNumber}',
          snackPosition: SnackPosition.TOP,
          backgroundColor: AppTheme.secondaryColor,
          colorText: Colors.white,
          margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        );
        loadData();
      } else {
        Get.snackbar(
          'Error',
          'Failed to update status. Please try again.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('Error confirming pickup: $e');
    }
  }

  void confirmDelivery(DeliveryModel delivery) async {
    try {
      final res = await ApiService.patch('/orders/${delivery.id}/status', {
        'status': 'DELIVERED',
      });
      if (res.statusCode == 200) {
        Get.snackbar(
          'Order Delivered ✅',
          'Order #${delivery.orderNumber} has been delivered successfully!',
          snackPosition: SnackPosition.TOP,
          backgroundColor: AppTheme.successColor,
          colorText: Colors.white,
          margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        );
        loadData();
      } else {
        Get.snackbar(
          'Error',
          'Failed to update status. Please try again.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('Error confirming delivery: $e');
    }
  }

  void updateDeliveryStatus(DeliveryModel delivery, String newStatus) async {
    final backendStatus = newStatus.toUpperCase();
    try {
      final res = await ApiService.patch('/orders/${delivery.id}/status', {
        'status': backendStatus,
      });
      if (res.statusCode == 200) {
        loadData();
      }
    } catch (e) {
      debugPrint('Error updating delivery status: $e');
    }
  }

  void contactRestaurant(String phone) {
    Get.snackbar(
      'Contact Restaurant 📞',
      'Calling $phone...',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppTheme.primaryColor,
      colorText: Colors.white,
      margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      duration: const Duration(seconds: 2),
    );
  }

  void contactCustomer(String phone) {
    Get.snackbar(
      'Contact Customer 📞',
      'Calling $phone...',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppTheme.primaryColor,
      colorText: Colors.white,
      margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      duration: const Duration(seconds: 2),
    );
  }

  void updateProfile({
    required String name,
    required String phone,
    required String email,
    String? avatarUrl,
  }) async {
    try {
      final res = await ApiService.put('/driver/profile', {
        'fullName': name,
        'phoneNumber': phone,
        'email': email,
      });
      if (res.statusCode == 200) {
        loadData();
        Get.snackbar(
          'Profile Updated ✨',
          'Your profile has been updated successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: AppTheme.successColor,
          colorText: Colors.white,
          margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        );
      }
    } catch (e) {
      debugPrint('Error updating profile: $e');
    }
  }

  void updateVehicleInfo({
    required String vehicleType,
    required String vehicleNumber,
    String? vehiclePhoto,
  }) async {
    try {
      final res = await ApiService.put('/driver/profile', {
        'vehicleType': vehicleType,
        'licenseNumber': vehicleNumber,
      });
      if (res.statusCode == 200) {
        loadData();
        Get.snackbar(
          'Vehicle Updated 🚗',
          'Your vehicle information has been updated',
          snackPosition: SnackPosition.TOP,
          backgroundColor: AppTheme.successColor,
          colorText: Colors.white,
          margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        );
      }
    } catch (e) {
      debugPrint('Error updating vehicle info: $e');
    }
  }

  // Helper method to get delivery by ID
  DeliveryModel? getDeliveryById(String deliveryId) {
    try {
      return deliveries.firstWhere((delivery) => delivery.id == deliveryId);
    } catch (e) {
      return null;
    }
  }

  // Get active deliveries count
  int getActiveDeliveriesCount() {
    return activeDeliveries.length;
  }

  // Get today's earnings
  double getTodaysEarnings() {
    return stats.value.todayEarnings;
  }

  // Get weekly earnings
  double getWeeklyEarnings() {
    return stats.value.weeklyEarnings;
  }

  // Get total deliveries count
  int getTotalDeliveriesCount() {
    return driver.value.totalDeliveries;
  }

  // Get total earnings
  double getTotalEarnings() {
    return driver.value.totalEarnings;
  }

  // Check if driver is available
  bool isDriverAvailable() {
    return driver.value.isAvailable;
  }

  // Get driver rating
  double getDriverRating() {
    return driver.value.rating;
  }

  // Get destination address for navigation
  String getDestinationAddress(DeliveryModel delivery) {
    if (delivery.status.toUpperCase() == 'PICKED_UP') {
      return delivery.customerAddress;
    } else {
      return delivery.restaurantAddress;
    }
  }

  // Get destination name for navigation
  String getDestinationName(DeliveryModel delivery) {
    if (delivery.status.toUpperCase() == 'PICKED_UP') {
      return delivery.customerName;
    } else {
      return delivery.restaurantName;
    }
  }
}
