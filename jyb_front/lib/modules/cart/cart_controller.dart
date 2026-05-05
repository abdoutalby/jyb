// modules/cart/cart_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/data/models/cart_item_model.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import 'package:jyb_app/core/services/api_service.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/widgets/jyb_global_app_widgets.dart';

class CartController extends GetxController {
  // Cart items list
  var cartItems = <CartItemModel>[].obs;

  // Loading states
  var isLoading = false.obs;
  var isProcessingOrder = false.obs;

  // Promo code
  var promoCode = ''.obs;
  var discount = 0.0.obs;
  var promoApplied = false.obs;

  // Delivery info
  var deliveryAddress = '123 Main Street, Downtown'.obs;
  var deliveryFee = 2.99.obs;
  var selectedPaymentMethod = 'Cash on Delivery'.obs;

  // Computed values
  double get subtotal =>
      cartItems.fold(0, (sum, item) => sum + item.totalPrice);
  double get total => subtotal + deliveryFee.value - discount.value;
  int get itemCount => cartItems.fold(0, (sum, item) => sum + item.quantity);

  // Payment methods
  final List<Map<String, dynamic>> paymentMethods = [
    {'name': 'Cash on Delivery', 'icon': Iconsax.money, 'selected': true},
  ];

  @override
  void onInit() {
    super.onInit();
    loadCartItems();
  }

  void loadCartItems() {
    isLoading.value = true;
    // In a real app, load from local storage
    isLoading.value = false;
  }

  void addItemToCart(CartItemModel item) {
    // Multi-restaurant protection
    if (cartItems.isNotEmpty && cartItems.first.restaurantId != item.restaurantId) {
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
                const Icon(Iconsax.warning_2, size: 60, color: Colors.orange),
                const SizedBox(height: 16),
                const JybText(
                  'Replace Cart?',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                const SizedBox(height: 8),
                JybText(
                  'Your cart contains items from ${cartItems.first.restaurantName}. Do you want to clear it and add items from ${item.restaurantName} instead?',
                  textAlign: TextAlign.center,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: JybSecondaryButton(
                        text: 'Cancel',
                        onPressed: () => Get.back(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: JybPrimaryButton(
                        text: 'Clear & Add',
                        onPressed: () {
                          cartItems.clear();
                          cartItems.add(item);
                          Get.back();
                          Get.snackbar(
                            'Cart Updated',
                            'Previous items cleared and ${item.name} added.',
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: AppTheme.primaryColor,
                            colorText: Colors.white,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      return;
    }

    final index = cartItems.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      cartItems[index].quantity += item.quantity;
      cartItems.refresh();
    } else {
      cartItems.add(item);
    }
    
    // Optional: show snackbar if not already shown by the UI
  }

  void updateQuantity(CartItemModel item, int newQuantity) {
    if (newQuantity < 1) return;

    final index = cartItems.indexOf(item);
    if (index != -1) {
      cartItems[index].quantity = newQuantity;
      cartItems.refresh();

      Get.snackbar(
        'Updated',
        '${item.name} quantity updated',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 1),
        backgroundColor: Colors.green,
        colorText: Colors.white,
        margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      );
    }
  }

  void removeFromCart(CartItemModel item) {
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
                Iconsax.trash,
                size: ResponsiveHelper.getWidth(60),
                color: Colors.red,
              ),
              SizedBox(height: ResponsiveHelper.getHeight(16)),
              Text(
                'Remove Item',
                style: TextStyle(
                  fontSize: ResponsiveHelper.getFontSize(20),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: ResponsiveHelper.getHeight(8)),
              Text(
                'Are you sure you want to remove ${item.name} from your cart?',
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
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          vertical: ResponsiveHelper.getHeight(12),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            ResponsiveHelper.getWidth(8),
                          ),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(14),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: ResponsiveHelper.getWidth(12)),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        cartItems.remove(item);
                        Get.back();
                        Get.snackbar(
                          'Removed',
                          '${item.name} removed from cart',
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                          margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: EdgeInsets.symmetric(
                          vertical: ResponsiveHelper.getHeight(12),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            ResponsiveHelper.getWidth(8),
                          ),
                        ),
                      ),
                      child: Text(
                        'Remove',
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(14),
                        ),
                      ),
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

  void clearCart() {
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
                Iconsax.warning_2,
                size: ResponsiveHelper.getWidth(60),
                color: Colors.orange,
              ),
              SizedBox(height: ResponsiveHelper.getHeight(16)),
              Text(
                'Clear Cart',
                style: TextStyle(
                  fontSize: ResponsiveHelper.getFontSize(20),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: ResponsiveHelper.getHeight(8)),
              Text(
                'Are you sure you want to clear your entire cart?',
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
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(14),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: ResponsiveHelper.getWidth(12)),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        cartItems.clear();
                        Get.back();
                        Get.snackbar(
                          'Cleared',
                          'Cart has been cleared',
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.orange,
                          colorText: Colors.white,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),
                      child: Text(
                        'Clear All',
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(14),
                        ),
                      ),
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

  void applyPromoCode() {
    if (promoCode.value.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a promo code',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Simulate promo code validation
    if (promoCode.value.toUpperCase() == 'SAVE20') {
      discount.value = subtotal * 0.2;
      promoApplied.value = true;
      Get.snackbar(
        'Success',
        'Promo code applied! You saved \$${discount.value.toStringAsFixed(2)}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Invalid Code',
        'The promo code is invalid or expired',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void removePromoCode() {
    discount.value = 0;
    promoApplied.value = false;
    promoCode.value = '';
    Get.snackbar(
      'Removed',
      'Promo code removed',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );
  }

  void selectPaymentMethod(String method) {
    selectedPaymentMethod.value = method;
    for (var i = 0; i < paymentMethods.length; i++) {
      paymentMethods[i]['selected'] = paymentMethods[i]['name'] == method;
    }
  }

  void changeAddress() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: ResponsiveHelper.getWidth(24),
          right: ResponsiveHelper.getWidth(24),
          top: ResponsiveHelper.getWidth(24),
          bottom: ResponsiveHelper.getWidth(24) + MediaQuery.of(Get.context!).viewInsets.bottom,
        ),
        decoration: BoxDecoration(
          color: Theme.of(Get.context!).scaffoldBackgroundColor,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(ResponsiveHelper.getWidth(24)),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Delivery Address',
                style: TextStyle(
                  fontSize: ResponsiveHelper.getFontSize(20),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: ResponsiveHelper.getHeight(16)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveHelper.getWidth(16),
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(
                    ResponsiveHelper.getWidth(12),
                  ),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Enter your delivery address',
                    border: InputBorder.none,
                    hintStyle: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(14),
                    ),
                  ),
                  onChanged: (value) {
                    deliveryAddress.value = value;
                  },
                ),
              ),
              SizedBox(height: ResponsiveHelper.getHeight(24)),
              ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(
                    double.infinity,
                    ResponsiveHelper.getHeight(50),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.getWidth(12),
                    ),
                  ),
                ),
                child: Text(
                  'Save Address',
                  style: TextStyle(fontSize: ResponsiveHelper.getFontSize(16)),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  void proceedToCheckout() async {
    if (cartItems.isEmpty) {
      Get.snackbar(
        'Empty Cart',
        'Please add items to your cart before checkout',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    final restaurantIds = cartItems.map((item) => item.restaurantId.toString()).toSet();
    if (restaurantIds.length > 1) {
      Get.snackbar(
        'Multiple Restaurants',
        'Please place separate orders for each restaurant.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isProcessingOrder.value = true;

    // Build the items list for backend
    final List<Map<String, dynamic>> orderItems = cartItems
        .map(
          (item) => {
            'menuItemId': item.id.toString(),
            'quantity': item.quantity,
          },
        )
        .toList();

    // In JYB, backend expects a restaurant ID and inline address details
    final payload = {
      'restaurantId': cartItems.first.restaurantId.toString(),
      'items': orderItems,
      'deliveryStreet': deliveryAddress.value,
      'deliveryCity': 'Downtown',
      'deliveryPostalCode': '10001',
      'deliveryLatitude': 40.7128,
      'deliveryLongitude': -74.0060,
      'specialInstructions': promoApplied.value ? 'Promo code: ${promoCode.value}' : null,
    };

    try {
      final response = await ApiService.post('/orders', payload);
      isProcessingOrder.value = false;

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        if (body['success'] == true) {
          // Show success dialog
          Get.dialog(
            Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.getWidth(16),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(ResponsiveHelper.getWidth(24)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Iconsax.tick_circle,
                      size: ResponsiveHelper.getWidth(80),
                      color: Colors.green,
                    ),
                    SizedBox(height: ResponsiveHelper.getHeight(16)),
                    Text(
                      'Order Placed!',
                      style: TextStyle(
                        fontSize: ResponsiveHelper.getFontSize(24),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: ResponsiveHelper.getHeight(8)),
                    Text(
                      body['message'] ??
                          'Your order has been placed successfully',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: ResponsiveHelper.getFontSize(14),
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: ResponsiveHelper.getHeight(24)),
                    ElevatedButton(
                      onPressed: () {
                        Get.back(); // Close dialog
                        cartItems.clear(); // Clear cart
                        Get.back(); // Go back to home
                        Get.snackbar(
                          'Thank You!',
                          'Your order has been placed',
                          snackPosition: SnackPosition.TOP,
                          backgroundColor: Colors.green,
                          colorText: Colors.white,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(
                          double.infinity,
                          ResponsiveHelper.getHeight(50),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            ResponsiveHelper.getWidth(12),
                          ),
                        ),
                      ),
                      child: Text(
                        'Continue Shopping',
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            barrierDismissible: false,
          );
          return;
        } else {
          Get.snackbar(
            'Order Failed',
            body['message'] ?? 'There was an issue processing your order.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } else {
        String? message;
        try {
          final Map<String, dynamic> body = json.decode(response.body);
          message = body['message'];
        } catch (_) {}
        Get.snackbar(
          'Order Error',
          message ??
              'Failed to place order. Server responded with ${response.statusCode}',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      isProcessingOrder.value = false;
      Get.snackbar(
        'Error',
        'Failed to connect to the server: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
