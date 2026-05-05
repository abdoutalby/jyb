// modules/restaurant/restaurant_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/core/routes/app_routes.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import 'package:jyb_app/modules/home/home_controller.dart';
import 'package:jyb_app/modules/cart/cart_controller.dart';
import 'package:jyb_app/data/models/cart_item_model.dart';
import 'package:jyb_app/modules/restaurant/restaurant_controller.dart';
import 'package:jyb_app/modules/restaurant/food_details_bottom_sheet.dart';
import 'package:jyb_app/modules/reviews/reviews_screen.dart';

class RestaurantScreen extends GetView<RestaurantController> {
  const RestaurantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();
    final restaurantController = controller;

    return Obx(() {
      final r = restaurantController.restaurant;
      return Scaffold(
        appBar: AppBar(
          title: Text(
            r['name'] ?? '',
            style: TextStyle(fontSize: ResponsiveHelper.getFontSize(18)),
          ),
          actions: [
            IconButton(
              onPressed: () {
                restaurantController.toggleFavorite();
                homeController.toggleFavorite(r['id']);
              },
              icon: Icon(
                Iconsax.heart,
                color: r['isFavorite'] == true ? Colors.red : Colors.grey,
              ),
            ),
            Obx(() {
              final cartController = Get.find<CartController>();
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    onPressed: () => Get.toNamed(AppRoutes.cart),
                    icon: const Icon(Iconsax.shopping_cart),
                  ),
                  if (cartController.itemCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${cartController.itemCount}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () => restaurantController.fetchRestaurantData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Image.network(
                      r['image'] ??
                          'https://images.pexels.com/photos/825661/pexels-photo-825661.jpeg?w=400',
                      height: ResponsiveHelper.getHeight(200),
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: ResponsiveHelper.getHeight(200),
                          color: Colors.grey[300],
                          child: const Icon(Iconsax.shop, size: 50),
                        );
                      },
                    ),
                    Container(
                      height: ResponsiveHelper.getHeight(200),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.6),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: ResponsiveHelper.getHeight(16),
                      left: ResponsiveHelper.getWidth(16),
                      right: ResponsiveHelper.getWidth(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r['name'] ?? '',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(24),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: ResponsiveHelper.getHeight(4)),
                          Wrap(
                            spacing: ResponsiveHelper.getWidth(12),
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Iconsax.star,
                                    size: ResponsiveHelper.getWidth(16),
                                    color: Colors.amber,
                                  ),
                                  SizedBox(width: ResponsiveHelper.getWidth(4)),
                                  Text(
                                    (r['rating'] ?? 4.5).toString(),
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Iconsax.clock,
                                    size: ResponsiveHelper.getWidth(16),
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: ResponsiveHelper.getWidth(4)),
                                  Text(
                                    r['deliveryTime'] ?? '20-30',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Iconsax.money,
                                    size: ResponsiveHelper.getWidth(16),
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: ResponsiveHelper.getWidth(4)),
                                  Text(
                                    'Min \$${(r['minOrder'] ?? 10.0).toString()}',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveHelper.getWidth(12),
                          vertical: ResponsiveHelper.getHeight(6),
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(
                            ResponsiveHelper.getWidth(20),
                          ),
                        ),
                        child: Text(
                          r['cuisine'] ?? 'General',
                          style: TextStyle(
                            color: AppTheme.primaryColor,
                            fontSize: ResponsiveHelper.getFontSize(12),
                          ),
                        ),
                      ),

                      SizedBox(height: ResponsiveHelper.getHeight(16)),

                      SizedBox(height: ResponsiveHelper.getHeight(24)),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Ratings & Reviews',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(16),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Get.toNamed(
                                AppRoutes.reviews,
                                arguments: {
                                  'restaurantId': r['id'],
                                  'title': r['name'] ?? 'Restaurant',
                                },
                              );
                            },
                            child: const Text('See All'),
                          ),
                        ],
                      ),

                      SizedBox(height: ResponsiveHelper.getHeight(8)),

                      Text(
                        'Menu',
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(20),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(16)),

                      if (restaurantController.isLoading.value) ...[
                        Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: ResponsiveHelper.getHeight(24),
                            ),
                            child: CircularProgressIndicator(
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                      ] else ...[
                        if (restaurantController.menuItems.isEmpty)
                          Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveHelper.getHeight(24),
                              ),
                              child: Text(
                                'No menu items available right now',
                                style: TextStyle(
                                  fontSize: ResponsiveHelper.getFontSize(14),
                                  color: Colors.grey[600],
                                ),
                              ),
                            ),
                          )
                        else
                          Column(
                            children: restaurantController.menuItems.map((
                              item,
                            ) {
                              return GestureDetector(
                                onTap: () {
                                  Get.bottomSheet(
                                    FoodDetailsBottomSheet(
                                      food: item,
                                      restaurantName: r['name'] ?? 'Restaurant',
                                      restaurantId: r['id'],
                                    ),
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                  );
                                },
                                child: _buildMenuItem(
                                  item['id'],
                                  item['name'] ?? '',
                                  item['description'] ?? '',
                                  (item['price'] ?? 0.0).toDouble(),
                                  item['image'] ??
                                      'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?w=400',
                                  r['name'] ?? 'Restaurant',
                                  r['id'],
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildMenuItem(
    dynamic id,
    String name,
    String description,
    double price,
    String image,
    String restaurantName,
    dynamic restaurantId,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: ResponsiveHelper.getHeight(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Get.bottomSheet(
              FoodDetailsBottomSheet(
                food: {
                  'id': id,
                  'name': name,
                  'description': description,
                  'price': price,
                  'image': image,
                },
                restaurantName: restaurantName,
                restaurantId: restaurantId,
              ),
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
            );
          },
          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
          child: Padding(
            padding: EdgeInsets.all(ResponsiveHelper.getWidth(12)),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    ResponsiveHelper.getWidth(12),
                  ),
                  child: Image.network(
                    image,
                    width: ResponsiveHelper.getWidth(80),
                    height: ResponsiveHelper.getWidth(80),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: ResponsiveHelper.getWidth(80),
                      height: ResponsiveHelper.getWidth(80),
                      color: Colors.grey[100],
                      child: const Icon(Iconsax.image, color: Colors.grey),
                    ),
                  ),
                ),
                SizedBox(width: ResponsiveHelper.getWidth(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(16),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(4)),
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(12),
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(8)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '\$${price.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(16),
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              final CartController cartController =
                                  Get.isRegistered<CartController>()
                                  ? Get.find<CartController>()
                                  : Get.put(CartController());

                              cartController.addItemToCart(
                                CartItemModel(
                                  id: id,
                                  name: name,
                                  description: description,
                                  price: price,
                                  image: image,
                                  restaurantId: restaurantId,
                                  restaurantName: restaurantName,
                                  quantity: 1,
                                ),
                              );

                              Get.snackbar(
                                'Added to Cart',
                                '$name added to cart',
                                snackPosition: SnackPosition.TOP,
                                backgroundColor: Colors.green,
                                colorText: Colors.white,
                                duration: const Duration(seconds: 1),
                                margin: EdgeInsets.all(
                                  ResponsiveHelper.getWidth(16),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Iconsax.add,
                                color: Colors.white,
                                size: 18,
                              ),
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
        ),
      ),
    );
  }
}
