import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import 'package:jyb_app/data/models/cart_item_model.dart';
import 'package:jyb_app/modules/cart/cart_controller.dart';
import 'package:jyb_app/widgets/jyb_global_app_widgets.dart';

class FoodDetailsBottomSheet extends StatefulWidget {
  final Map<String, dynamic> food;
  final String restaurantName;
  final dynamic restaurantId;

  const FoodDetailsBottomSheet({
    Key? key,
    required this.food,
    required this.restaurantName,
    required this.restaurantId,
  }) : super(key: key);

  @override
  State<FoodDetailsBottomSheet> createState() => _FoodDetailsBottomSheetState();
}

class _FoodDetailsBottomSheetState extends State<FoodDetailsBottomSheet> {
  int quantity = 1;

  void _increment() {
    setState(() => quantity++);
  }

  void _decrement() {
    if (quantity > 1) setState(() => quantity--);
  }

  void _addToCart() {
    final CartController cartController = Get.isRegistered<CartController>()
        ? Get.find<CartController>()
        : Get.put(CartController());

    cartController.addItemToCart(
      CartItemModel(
        id: widget.food['id'] ?? DateTime.now().millisecondsSinceEpoch,
        name: widget.food['name'] ?? 'Unknown Item',
        description: widget.food['description'] ?? '',
        price: (widget.food['price'] ?? 0.0).toDouble(),
        image: widget.food['image'] ?? 'https://via.placeholder.com/150',
        restaurantId: widget.restaurantId,
        restaurantName: widget.restaurantName,
        quantity: quantity,
      ),
    );

    Get.back(); // close bottom sheet
    Get.snackbar(
      'Added to Cart',
      '${widget.food['name']} added to cart',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppTheme.successColor,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final price = (widget.food['price'] ?? 0.0).toDouble();
    final totalPrice = price * quantity;
    final String image = widget.food['image'] ?? 'https://via.placeholder.com/400';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: EdgeInsets.only(top: ResponsiveHelper.getHeight(12), bottom: ResponsiveHelper.getHeight(8)),
              width: ResponsiveHelper.getWidth(40),
              height: ResponsiveHelper.getHeight(4),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                    child: Image.network(
                      image,
                      height: ResponsiveHelper.getHeight(250),
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: ResponsiveHelper.getHeight(250),
                        color: Colors.grey[200],
                        child: const Center(child: Icon(Iconsax.image, size: 50, color: Colors.grey)),
                      ),
                    ),
                  ),
                  
                  Padding(
                    padding: EdgeInsets.all(ResponsiveHelper.getWidth(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title and Price
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                widget.food['name'] ?? 'Unknown Item',
                                style: TextStyle(
                                  fontSize: ResponsiveHelper.getFontSize(22),
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              '\$${price.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: ResponsiveHelper.getFontSize(22),
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: ResponsiveHelper.getHeight(12)),
                        
                        // Description
                        if (widget.food['description'] != null)
                          Text(
                            widget.food['description'],
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(14),
                              color: AppTheme.textSecondary,
                              height: 1.5,
                            ),
                          ),
                        
                        SizedBox(height: ResponsiveHelper.getHeight(32)),
                        
                        // Quantity selector
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildQuantityButton(
                              icon: Iconsax.minus,
                              onTap: _decrement,
                              isActive: quantity > 1,
                            ),
                            SizedBox(width: ResponsiveHelper.getWidth(24)),
                            Text(
                              quantity.toString(),
                              style: TextStyle(
                                fontSize: ResponsiveHelper.getFontSize(20),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: ResponsiveHelper.getWidth(24)),
                            _buildQuantityButton(
                              icon: Iconsax.add,
                              onTap: _increment,
                              isActive: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Bottom action area
          Container(
            padding: EdgeInsets.all(ResponsiveHelper.getWidth(24)),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: JybPrimaryButton(
                onPressed: _addToCart,
                text: 'Add to Cart - \$${totalPrice.toStringAsFixed(2)}',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButton({required IconData icon, required VoidCallback onTap, required bool isActive}) {
    return InkWell(
      onTap: isActive ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(ResponsiveHelper.getWidth(12)),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primaryColor.withValues(alpha: 0.1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: isActive ? AppTheme.primaryColor : Colors.grey[400],
          size: ResponsiveHelper.getWidth(24),
        ),
      ),
    );
  }
}
