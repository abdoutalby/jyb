// modules/cart/cart_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/modules/cart/cart_controller.dart';
import 'package:jyb_app/modules/home/home_controller.dart';
import 'package:jyb_app/core/routes/app_routes.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';

import '../../data/models/cart_item_model.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CartController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Cart',
          style: TextStyle(fontSize: ResponsiveHelper.getFontSize(20)),
        ),
        actions: [
          if (controller.cartItems.isNotEmpty)
            TextButton(
              onPressed: controller.clearCart,
              child: Text(
                'Clear All',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: ResponsiveHelper.getFontSize(14),
                ),
              ),
            ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.cartItems.isEmpty) {
          return _buildEmptyCart();
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                itemCount: controller.cartItems.length,
                itemBuilder: (context, index) {
                  final item = controller.cartItems[index];
                  return _buildCartItem(item, controller);
                },
              ),
            ),
            _buildCartSummary(controller),
          ],
        );
      }),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Iconsax.shopping_cart,
            size: ResponsiveHelper.getWidth(100),
            color: Colors.grey[300],
          ),
          SizedBox(height: ResponsiveHelper.getHeight(16)),
          Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(20),
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: ResponsiveHelper.getHeight(8)),
          Text(
            'Add items to get started',
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(14),
              color: Colors.grey[500],
            ),
          ),
          SizedBox(height: ResponsiveHelper.getHeight(24)),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveHelper.getWidth(24),
            ),
            child: SizedBox(
              width: double.infinity,
              height: ResponsiveHelper.getHeight(50),
              child: ElevatedButton(
                onPressed: () {
                  Get.toNamed(AppRoutes.browseRestaurants);
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.getWidth(12),
                    ),
                  ),
                ),
                child: Text(
                  'Browse Restaurants',
                  style: TextStyle(fontSize: ResponsiveHelper.getFontSize(16)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartItemModel item, CartController controller) {
    return Container(
      margin: EdgeInsets.only(bottom: ResponsiveHelper.getHeight(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: ResponsiveHelper.getWidth(10),
            offset: Offset(0, ResponsiveHelper.getHeight(2)),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(ResponsiveHelper.getWidth(12)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(
                ResponsiveHelper.getWidth(12),
              ),
              child: Image.network(
                item.image,
                width: ResponsiveHelper.getWidth(80),
                height: ResponsiveHelper.getHeight(80),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: ResponsiveHelper.getWidth(80),
                    height: ResponsiveHelper.getHeight(80),
                    color: Colors.grey[200],
                    child: const Icon(Iconsax.danger, color: Colors.grey),
                  );
                },
              ),
            ),
            SizedBox(width: ResponsiveHelper.getWidth(12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: ResponsiveHelper.getFontSize(16),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => controller.removeFromCart(item),
                        child: Icon(
                          Iconsax.trash,
                          size: ResponsiveHelper.getWidth(20),
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(4)),
                  Text(
                    item.restaurantName,
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(12),
                      color: Colors.grey[600],
                    ),
                  ),
                  if (item.isVegetarian) ...[
                    SizedBox(height: ResponsiveHelper.getHeight(4)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveHelper.getWidth(6),
                        vertical: ResponsiveHelper.getHeight(2),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(
                          ResponsiveHelper.getWidth(4),
                        ),
                      ),
                      child: Text(
                        'Vegetarian',
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(10),
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: ResponsiveHelper.getHeight(8)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${item.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: ResponsiveHelper.getFontSize(16),
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(
                            ResponsiveHelper.getWidth(8),
                          ),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => controller.updateQuantity(
                                item,
                                item.quantity - 1,
                              ),
                              icon: Icon(
                                Iconsax.minus,
                                size: ResponsiveHelper.getWidth(18),
                              ),
                              padding: EdgeInsets.zero,
                              constraints: BoxConstraints(
                                minWidth: ResponsiveHelper.getWidth(36),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: ResponsiveHelper.getWidth(12),
                              ),
                              child: Text(
                                item.quantity.toString(),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: ResponsiveHelper.getFontSize(14),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => controller.updateQuantity(
                                item,
                                item.quantity + 1,
                              ),
                              icon: Icon(
                                Iconsax.add,
                                size: ResponsiveHelper.getWidth(18),
                              ),
                              padding: EdgeInsets.zero,
                              constraints: BoxConstraints(
                                minWidth: ResponsiveHelper.getWidth(36),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartSummary(CartController controller) {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: ResponsiveHelper.getWidth(10),
              offset: Offset(0, -ResponsiveHelper.getHeight(2)),
            ),
          ],
        ),
        child: Column(
          children: [
            // Promo Code Section - Simplified
            Padding(
              padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
              child: Column(
                children: [
                  if (!controller.promoApplied.value) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: ResponsiveHelper.getHeight(50),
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
                              onChanged: (value) =>
                                  controller.promoCode.value = value,
                              decoration: InputDecoration(
                                hintText: 'Enter promo code',
                                border: InputBorder.none,
                                hintStyle: TextStyle(
                                  fontSize: ResponsiveHelper.getFontSize(14),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: ResponsiveHelper.getWidth(12)),
                        Container(
                          width: ResponsiveHelper.getWidth(80),
                          height: ResponsiveHelper.getHeight(50),
                          child: ElevatedButton(
                            onPressed: controller.applyPromoCode,
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  ResponsiveHelper.getWidth(12),
                                ),
                              ),
                            ),
                            child: Text(
                              'Apply',
                              style: TextStyle(
                                fontSize: ResponsiveHelper.getFontSize(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Container(
                      padding: EdgeInsets.all(ResponsiveHelper.getWidth(12)),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(
                          ResponsiveHelper.getWidth(12),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Iconsax.discount_shape,
                            color: Colors.green,
                            size: ResponsiveHelper.getWidth(20),
                          ),
                          SizedBox(width: ResponsiveHelper.getWidth(12)),
                          Expanded(
                            child: Text(
                              'Promo code applied! You saved \$${controller.discount.value.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: ResponsiveHelper.getFontSize(12),
                                color: Colors.green,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: controller.removePromoCode,
                            child: Icon(
                              Iconsax.close_square,
                              size: ResponsiveHelper.getWidth(20),
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Delivery Address
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveHelper.getWidth(16),
              ),
              child: GestureDetector(
                onTap: controller.changeAddress,
                child: Container(
                  padding: EdgeInsets.all(ResponsiveHelper.getWidth(12)),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.getWidth(12),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Iconsax.location,
                        color: AppTheme.primaryColor,
                        size: ResponsiveHelper.getWidth(20),
                      ),
                      SizedBox(width: ResponsiveHelper.getWidth(12)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Delivery Address',
                              style: TextStyle(
                                fontSize: ResponsiveHelper.getFontSize(12),
                                color: Colors.grey[600],
                              ),
                            ),
                            SizedBox(height: ResponsiveHelper.getHeight(2)),
                            Text(
                              controller.deliveryAddress.value,
                              style: TextStyle(
                                fontSize: ResponsiveHelper.getFontSize(14),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Iconsax.arrow_right_3,
                        size: ResponsiveHelper.getWidth(20),
                        color: Colors.grey[400],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: ResponsiveHelper.getHeight(16)),

            // Price Details
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveHelper.getWidth(16),
              ),
              child: Column(
                children: [
                  _buildPriceRow(
                    'Subtotal',
                    '\$${controller.subtotal.toStringAsFixed(2)}',
                  ),
                  _buildPriceRow(
                    'Delivery Fee',
                    '\$${controller.deliveryFee.value.toStringAsFixed(2)}',
                  ),
                  if (controller.discount.value > 0)
                    _buildPriceRow(
                      'Discount',
                      '-\$${controller.discount.value.toStringAsFixed(2)}',
                      isDiscount: true,
                    ),
                  Divider(
                    height: ResponsiveHelper.getHeight(24),
                    thickness: 1,
                    color: Colors.grey[200],
                  ),
                  _buildPriceRow(
                    'Total',
                    '\$${controller.total.toStringAsFixed(2)}',
                    isTotal: true,
                  ),
                ],
              ),
            ),

            SizedBox(height: ResponsiveHelper.getHeight(16)),

            // Payment Methods
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveHelper.getWidth(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Payment Method',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(14),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  Wrap(
                    spacing: ResponsiveHelper.getWidth(12),
                    runSpacing: ResponsiveHelper.getHeight(8),
                    children: controller.paymentMethods.map((method) {
                      final isSelected =
                          controller.selectedPaymentMethod.value ==
                          method['name'];
                      return GestureDetector(
                        onTap: () =>
                            controller.selectPaymentMethod(method['name']),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveHelper.getWidth(16),
                            vertical: ResponsiveHelper.getHeight(10),
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primaryColor
                                : Colors.white,
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : Colors.grey[300]!,
                              width: ResponsiveHelper.getWidth(1.5),
                            ),
                            borderRadius: BorderRadius.circular(
                              ResponsiveHelper.getWidth(8),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                method['icon'],
                                size: ResponsiveHelper.getWidth(18),
                                color: isSelected
                                    ? Colors.white
                                    : Colors.grey[600],
                              ),
                              SizedBox(width: ResponsiveHelper.getWidth(8)),
                              Text(
                                method['name'],
                                style: TextStyle(
                                  fontSize: ResponsiveHelper.getFontSize(13),
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.grey[600],
                                  fontWeight: isSelected
                                      ? FontWeight.w500
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            SizedBox(height: ResponsiveHelper.getHeight(24)),

            // Checkout Button
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveHelper.getWidth(24),
                vertical: ResponsiveHelper.getHeight(16),
              ),
              child: SizedBox(
                width: double.infinity,
                height: ResponsiveHelper.getHeight(55),
                child: ElevatedButton(
                  onPressed: controller.proceedToCheckout,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        ResponsiveHelper.getWidth(12),
                      ),
                    ),
                  ),
                  child: controller.isProcessingOrder.value
                      ? SizedBox(
                          height: ResponsiveHelper.getHeight(20),
                          width: ResponsiveHelper.getWidth(20),
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Proceed to Checkout (${controller.itemCount} items)',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.getFontSize(16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(
    String label,
    String amount, {
    bool isDiscount = false,
    bool isTotal = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: ResponsiveHelper.getHeight(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(isTotal ? 16 : 14),
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isDiscount
                  ? Colors.green
                  : (isTotal ? AppTheme.textPrimary : Colors.grey[600]),
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(isTotal ? 18 : 14),
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isDiscount
                  ? Colors.green
                  : (isTotal ? AppTheme.primaryColor : Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }
}
