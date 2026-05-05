// modules/owner/owner_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:jyb_app/core/services/api_service.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import 'package:jyb_app/data/models/api_mappers.dart';
import 'package:jyb_app/data/models/owner_models.dart';
import 'package:jyb_app/core/routes/app_routes.dart';

import 'orderdetails/order_details_screen.dart';

class OwnerController extends GetxController {
  var restaurant = OwnerRestaurantModel.getMockRestaurant().obs;
  var menuItems = <OwnerMenuItemModel>[].obs;
  var allMenuItems = <OwnerMenuItemModel>[].obs;
  var orders = <OwnerOrderModel>[].obs;
  var stats = OwnerStatsModel.getMockStats().obs;

  var selectedTabIndex = 0.obs;
  var isLoading = false.obs;
  var isRefreshing = false.obs;
  var selectedCategory = 'All'.obs;
  var categories = <String>['All'].obs;
  final categoryIds = <String, dynamic>{};

  bool get hasRestaurant => restaurant.value.id != null && restaurant.value.id.toString().isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    isLoading.value = true;
    try {
      await _loadOwnerRestaurant();
      if (hasRestaurant) {
        await Future.wait([
          _loadMenu(),
          _loadOrders(),
        ]);
      } else {
        menuItems.clear();
        allMenuItems.clear();
        orders.clear();
      }
      stats.value = ApiMappers.ownerStats(orders, restaurant.value.rating);
    } catch (e) {
      debugPrint('Error loading owner data: $e');
      _showError('Unable to load restaurant dashboard');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshData() async {
    isRefreshing.value = true;
    await loadData();
    isRefreshing.value = false;
  }

  void changeTab(int index) {
    selectedTabIndex.value = index;
  }

  Future<void> _loadOwnerRestaurant() async {
    final meResponse = await ApiService.get('/auth/me');
    String ownerEmail = '';
    if (meResponse.statusCode == 200) {
      final meBody = json.decode(meResponse.body);
      final data = meBody is Map ? meBody['data'] : null;
      if (data is Map) ownerEmail = data['email']?.toString() ?? '';
    }

    final restaurantsResponse = await ApiService.get(
      '/restaurants',
      query: ApiService.pageable(size: 100),
    );
    if (restaurantsResponse.statusCode != 200) return;

    final body = json.decode(restaurantsResponse.body);
    final content = ApiMappers.pageContent(body is Map ? body['data'] : body);
    final owned = content.cast<dynamic>().firstWhereOrNull((item) {
      return item is Map && item['ownerEmail']?.toString() == ownerEmail;
    });

    if (owned == null) {
      restaurant.value = OwnerRestaurantModel(
        id: '',
        name: 'Create Your Restaurant',
        image: ApiMappers.restaurantPlaceholder,
        cuisine: '',
        rating: 0,
        totalOrders: 0,
        totalRevenue: 0,
        isOpen: false,
        address: '',
        phone: '',
        email: ownerEmail,
        openingHours: const [''],
        minOrder: 0,
        deliveryFee: 0,
      );
      return;
    }

    restaurant.value = ApiMappers.ownerRestaurant(owned);
  }

  Future<void> _loadMenu() async {
    final response = await ApiService.get('/restaurants/${restaurant.value.id}/menu');
    categories.value = ['All'];
    categoryIds.clear();
    allMenuItems.clear();
    menuItems.clear();

    if (response.statusCode != 200) return;
    final body = json.decode(response.body);
    final data = body is Map ? body['data'] : null;
    if (data is! List) return;

    for (final rawCategory in data) {
      if (rawCategory is! Map) continue;
      final categoryName = rawCategory['categoryName']?.toString() ?? 'General';
      final categoryId = rawCategory['categoryId'];
      if (!categories.contains(categoryName)) categories.add(categoryName);
      categoryIds[categoryName] = categoryId;
      final items = rawCategory['items'] is List ? rawCategory['items'] as List : const [];
      allMenuItems.addAll(items.map((item) => ApiMappers.ownerMenuItem(item, categoryName)));
    }
    filterByCategory(selectedCategory.value);
  }

  Future<void> _loadOrders() async {
    final response = await ApiService.get(
      '/orders/restaurant/${restaurant.value.id}',
      query: ApiService.pageable(),
    );
    if (response.statusCode != 200) return;
    final body = json.decode(response.body);
    orders.value = ApiMappers.pageContent(body['data']).map(ApiMappers.ownerOrder).toList();
  }

  OwnerOrderModel? getOrderById(dynamic orderId) {
    return orders.firstWhereOrNull((order) => order.id == orderId);
  }

  Future<void> updateRestaurant({
    required String name,
    required String cuisine,
    required String address,
    required String phone,
    required String image,
  }) async {
    final payload = {
      'name': name,
      'description': restaurant.value.name == 'Create Your Restaurant' ? '' : restaurant.value.name,
      'cuisineType': cuisine,
      'address': address,
      'city': _cityFromAddress(address),
      'openingHours': restaurant.value.openingHours.where((value) => value.isNotEmpty).join('\n'),
    };

    try {
      final response = hasRestaurant
          ? await ApiService.put('/restaurants/${restaurant.value.id}', payload)
          : await ApiService.post('/restaurants', payload);
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        if (body is Map && body['data'] != null) {
          restaurant.value = ApiMappers.ownerRestaurant(body['data']);
        }
        _showSuccess('Restaurant information updated successfully');
      } else {
        _showError('Unable to save restaurant');
      }
    } catch (e) {
      _showError('Unable to save restaurant: $e');
    }
  }

  Future<void> uploadRestaurantLogo(String filePath) async {
    if (!hasRestaurant) return;
    await _upload('/restaurants/${restaurant.value.id}/logo', filePath);
  }

  Future<void> uploadRestaurantCover(String filePath) async {
    if (!hasRestaurant) return;
    await _upload('/restaurants/${restaurant.value.id}/cover-image', filePath);
  }

  Future<void> addNewMenuItem({
    required String name,
    required double price,
    required String description,
    required String category,
    required String image,
  }) async {
    if (!hasRestaurant) {
      _showError('Create a restaurant before adding menu items');
      return;
    }

    try {
      final categoryId = await _ensureCategory(category == 'All' ? 'General' : category);
      final response = await ApiService.post('/restaurants/menu/items', {
        'categoryId': categoryId,
        'name': name,
        'description': description,
        'price': price,
        'preparationTimeMinutes': 15,
      });
      if (response.statusCode == 200) {
        await _loadMenu();
        final itemId = (json.decode(response.body) as Map)['data']?['id'];
        if (image.trim().isNotEmpty && !image.startsWith('http') && itemId != null) {
          await uploadMenuItemImage(itemId, image.trim());
        }
        _showSuccess('Menu item added successfully');
      } else {
        _showError('Unable to add menu item');
      }
    } catch (e) {
      _showError('Unable to add menu item: $e');
    }
  }

  Future<void> updateMenuItem(
    OwnerMenuItemModel item, {
    required String name,
    required double price,
    required String description,
    required String category,
    required String image,
  }) async {
    try {
      final categoryId = await _ensureCategory(category == 'All' ? item.category : category);
      final response = await ApiService.put('/restaurants/menu/items/${item.id}', {
        'categoryId': categoryId,
        'name': name,
        'description': description,
        'price': price,
        'preparationTimeMinutes': item.preparationTime ?? 15,
      });
      if (response.statusCode == 200) {
        if (image.trim().isNotEmpty && !image.startsWith('http')) {
          await uploadMenuItemImage(item.id, image.trim());
        }
        await _loadMenu();
        _showSuccess('Menu item updated successfully');
      } else {
        _showError('Unable to update menu item');
      }
    } catch (e) {
      _showError('Unable to update menu item: $e');
    }
  }

  Future<void> deleteMenuItem(OwnerMenuItemModel item) async {
    try {
      final response = await ApiService.delete('/restaurants/menu/items/${item.id}');
      if (response.statusCode == 200) {
        await _loadMenu();
        _showSuccess('Menu item deleted successfully');
      }
    } catch (e) {
      _showError('Unable to delete menu item: $e');
    }
  }

  Future<void> uploadMenuItemImage(dynamic itemId, String filePath) async {
    await _upload('/restaurants/menu/items/$itemId/image', filePath);
  }

  Future<void> toggleRestaurantStatus() async {
    if (!hasRestaurant) return;
    final newValue = !restaurant.value.isOpen;
    try {
      final response = await ApiService.patch(
        '/restaurants/${restaurant.value.id}/open-status',
        null,
        query: {'isOpen': newValue},
      );
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        restaurant.value = ApiMappers.ownerRestaurant(body['data']);
      }
    } catch (e) {
      _showError('Unable to update restaurant status: $e');
    }
  }

  Future<void> toggleItemAvailability(OwnerMenuItemModel item) async {
    try {
      final response = await ApiService.patch(
        '/restaurants/menu/items/${item.id}/availability',
        null,
        query: {'available': !item.isAvailable},
      );
      if (response.statusCode == 200) await _loadMenu();
    } catch (e) {
      _showError('Unable to update item availability: $e');
    }
  }

  void filterByCategory(String category) {
    selectedCategory.value = category;
    if (category == 'All') {
      menuItems.value = List.of(allMenuItems);
    } else {
      menuItems.value = allMenuItems.where((item) => item.category == category).toList();
    }
  }

  void viewOrderDetails(OwnerOrderModel order) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: Text(order.orderNumber, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                Text(order.status.toUpperCase(), style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 24),
            Text(order.customerName, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(order.deliveryAddress, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            const Divider(height: 32),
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
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)), Text('\$${order.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))]),
            const SizedBox(height: 32),
            if (order.status == 'pending' || order.status == 'preparing')
              Row(children: [
                if (order.status == 'pending') Expanded(child: OutlinedButton(onPressed: () { Get.back(); updateOrderStatus(order, 'cancelled'); }, child: const Text('Cancel'))),
                if (order.status == 'pending') const SizedBox(width: 16),
                Expanded(child: ElevatedButton(onPressed: () { Get.back(); updateOrderStatus(order, order.status == 'pending' ? 'preparing' : 'ready'); }, child: Text(order.status == 'pending' ? 'Accept Order' : 'Mark as Ready'))),
              ]),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void navigateToOrderDetails(OwnerOrderModel order) {
    Get.to(() => const OrderDetailsScreen(), arguments: order);
  }

  Future<void> updateOrderStatus(OwnerOrderModel order, String newStatus) async {
    final backendStatus = newStatus.toUpperCase();
    try {
      final response = await ApiService.patch('/orders/${order.id}/status', {
        'status': backendStatus,
      });
      if (response.statusCode == 200) {
        await _loadOrders();
        stats.value = ApiMappers.ownerStats(orders, restaurant.value.rating);
        _showSuccess('Order ${order.orderNumber} updated');
      } else {
        _showError('Unable to update order');
      }
    } catch (e) {
      _showError('Unable to update order: $e');
    }
  }

  List<OwnerOrderModel> getOrdersByStatus(String status) {
    return orders.where((order) => order.status == status).toList();
  }

  int getPendingOrdersCount() => orders.where((order) => order.status == 'pending').length;
  int getPreparingOrdersCount() => orders.where((order) => order.status == 'preparing').length;

  double getTodaysRevenue() {
    final today = DateTime.now();
    return orders
        .where((order) =>
            order.status == 'delivered' &&
            order.orderTime.day == today.day &&
            order.orderTime.month == today.month &&
            order.orderTime.year == today.year)
        .fold(0, (sum, order) => sum + order.total);
  }

  double getThisWeeksRevenue() {
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    return orders
        .where((order) => order.status == 'delivered' && order.orderTime.isAfter(weekAgo))
        .fold(0, (sum, order) => sum + order.total);
  }

  Map<String, int> getOrderStatistics() {
    return {
      'pending': orders.where((o) => o.status == 'pending').length,
      'preparing': orders.where((o) => o.status == 'preparing').length,
      'ready': orders.where((o) => o.status == 'ready').length,
      'delivered': orders.where((o) => o.status == 'delivered').length,
      'cancelled': orders.where((o) => o.status == 'cancelled').length,
    };
  }

  void addMenuItem() {}
  void editMenuItem(OwnerMenuItemModel item) {}
  void editRestaurant() {}

  Future<dynamic> _ensureCategory(String categoryName) async {
    if (categoryIds[categoryName] != null) return categoryIds[categoryName];
    final response = await ApiService.post('/restaurants/menu/categories', {
      'restaurantId': restaurant.value.id,
      'name': categoryName,
      'description': '',
      'displayOrder': categories.length,
    });
    if (response.statusCode != 200) throw Exception('Unable to create category');
    final body = json.decode(response.body);
    final categoryId = body['data']?['id'];
    categoryIds[categoryName] = categoryId;
    if (!categories.contains(categoryName)) categories.add(categoryName);
    return categoryId;
  }

  Future<void> _upload(String endpoint, String filePath) async {
    try {
      final response = await ApiService.multipartPost(endpoint, filePath: filePath);
      if (response.statusCode == 200) {
        await loadData();
        _showSuccess('Image uploaded successfully');
      } else {
        _showError('Unable to upload image');
      }
    } catch (e) {
      _showError('Unable to upload image: $e');
    }
  }

  String _cityFromAddress(String address) {
    final parts = address.split(',').map((value) => value.trim()).where((value) => value.isNotEmpty).toList();
    return parts.length > 1 ? parts[1] : (parts.isEmpty ? 'Unknown' : parts.first);
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
    );
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
    );
  }
  void logout() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
        ),
        child: Padding(
          padding: EdgeInsets.all(ResponsiveHelper.getWidth(24)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Iconsax.logout,
                size: ResponsiveHelper.getWidth(60),
                color: Colors.red,
              ),
              SizedBox(height: ResponsiveHelper.getHeight(16)),
              Text(
                'Logout',
                style: TextStyle(
                  fontSize: ResponsiveHelper.getFontSize(20),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: ResponsiveHelper.getHeight(8)),
              Text(
                'Are you sure you want to logout from your restaurant account?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: ResponsiveHelper.getFontSize(14),
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: ResponsiveHelper.getHeight(24)),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      child: Text('Cancel'),
                    ),
                  ),
                  SizedBox(width: ResponsiveHelper.getWidth(12)),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await ApiService.logout();
                        Get.offAllNamed(AppRoutes.login);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: Text('Logout'),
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
