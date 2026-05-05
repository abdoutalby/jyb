// modules/home/items_list_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import 'package:jyb_app/modules/home/home_controller.dart';

class ItemsListScreen extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> items;
  final String itemType; // 'food' or 'restaurant'

  const ItemsListScreen({
    super.key,
    required this.title,
    required this.items,
    required this.itemType,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: TextStyle(fontSize: ResponsiveHelper.getFontSize(20)),
        ),
        centerTitle: true,
      ),
      body: items.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Iconsax.shop,
              size: ResponsiveHelper.getWidth(80),
              color: Colors.grey[300],
            ),
            SizedBox(height: ResponsiveHelper.getHeight(16)),
            Text(
              'No items found',
              style: TextStyle(
                fontSize: ResponsiveHelper.getFontSize(18),
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      )
          : GridView.builder(
        padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: ResponsiveHelper.getWidth(12),
          mainAxisSpacing: ResponsiveHelper.getHeight(12),
          childAspectRatio: 0.75,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          if (itemType == 'restaurant') {
            return _buildRestaurantCard(item, controller);
          } else {
            return _buildFoodCard(item, controller);
          }
        },
      ),
    );
  }

  Widget _buildFoodCard(Map<String, dynamic> food, HomeController controller) {
    return GestureDetector(
      onTap: () => controller.viewFoodDetails(food),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: ResponsiveHelper.getWidth(10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(ResponsiveHelper.getWidth(16)),
                topRight: Radius.circular(ResponsiveHelper.getWidth(16)),
              ),
              child: Stack(
                children: [
                  Image.network(
                    food['image'],
                    height: ResponsiveHelper.getHeight(120),
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: ResponsiveHelper.getHeight(120),
                        color: Colors.grey[200],
                        child: Icon(Iconsax.danger, color: Colors.grey[400]),
                      );
                    },
                  ),
                  if (food['isVegetarian'] == true)
                    Positioned(
                      top: ResponsiveHelper.getHeight(8),
                      left: ResponsiveHelper.getWidth(8),
                      child: Container(
                        padding: EdgeInsets.all(ResponsiveHelper.getWidth(4)),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(4)),
                        ),
                        child: Icon(
                          Iconsax.health,
                          size: ResponsiveHelper.getWidth(12),
                          color: Colors.white,
                        ),
                      ),
                    ),
                  Positioned(
                    top: ResponsiveHelper.getHeight(8),
                    right: ResponsiveHelper.getWidth(8),
                    child: Container(
                      padding: EdgeInsets.all(ResponsiveHelper.getWidth(4)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Iconsax.star, size: ResponsiveHelper.getWidth(12), color: Colors.amber),
                          SizedBox(width: ResponsiveHelper.getWidth(2)),
                          Text(
                            food['rating'].toString(),
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(11),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(ResponsiveHelper.getWidth(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food['name'],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: ResponsiveHelper.getFontSize(14),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(4)),
                  Text(
                    food['restaurant'],
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(11),
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(8)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${food['price'].toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: ResponsiveHelper.getFontSize(16),
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => controller.viewFoodDetails(food),
                        child: Container(
                          padding: EdgeInsets.all(ResponsiveHelper.getWidth(6)),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor,
                            borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                          ),
                          child: Icon(
                            Iconsax.shopping_cart,
                            size: ResponsiveHelper.getWidth(16),
                            color: Colors.white,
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
    );
  }

  Widget _buildRestaurantCard(Map<String, dynamic> restaurant, HomeController controller) {
    return GestureDetector(
      onTap: () => controller.viewRestaurant(restaurant),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: ResponsiveHelper.getWidth(10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(ResponsiveHelper.getWidth(16)),
                topRight: Radius.circular(ResponsiveHelper.getWidth(16)),
              ),
              child: Stack(
                children: [
                  Image.network(
                    restaurant['image'],
                    height: ResponsiveHelper.getHeight(120),
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: ResponsiveHelper.getHeight(120),
                        color: Colors.grey[200],
                        child: Icon(Iconsax.shop, color: Colors.grey[400]),
                      );
                    },
                  ),
                  Positioned(
                    top: ResponsiveHelper.getHeight(8),
                    right: ResponsiveHelper.getWidth(8),
                    child: Container(
                      padding: EdgeInsets.all(ResponsiveHelper.getWidth(4)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Iconsax.star, size: ResponsiveHelper.getWidth(12), color: Colors.amber),
                          SizedBox(width: ResponsiveHelper.getWidth(2)),
                          Text(
                            restaurant['rating'].toString(),
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(11),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(ResponsiveHelper.getWidth(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          restaurant['name'],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: ResponsiveHelper.getFontSize(14),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(4)),
                  Text(
                    restaurant['cuisine'],
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(11),
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(8)),
                  Row(
                    children: [
                      Icon(Iconsax.clock, size: ResponsiveHelper.getWidth(12), color: Colors.grey[600]),
                      SizedBox(width: ResponsiveHelper.getWidth(4)),
                      Text(
                        restaurant['deliveryTime'],
                        style: TextStyle(fontSize: ResponsiveHelper.getFontSize(11), color: Colors.grey[600]),
                      ),
                      const Spacer(),
                      Text(
                        'Min \$${restaurant['minOrder']}',
                        style: TextStyle(fontSize: ResponsiveHelper.getFontSize(11), color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(4)),
                  Row(
                    children: [
                      Icon(Iconsax.location, size: ResponsiveHelper.getWidth(12), color: Colors.grey[600]),
                      SizedBox(width: ResponsiveHelper.getWidth(4)),
                      Text(
                        '${restaurant['distance']} km',
                        style: TextStyle(fontSize: ResponsiveHelper.getFontSize(11), color: Colors.grey[600]),
                      ),
                      const Spacer(),
                      Icon(Iconsax.truck_fast, size: ResponsiveHelper.getWidth(12), color: Colors.grey[600]),
                      SizedBox(width: ResponsiveHelper.getWidth(4)),
                      Text(
                        '\$${restaurant['deliveryFee']}',
                        style: TextStyle(fontSize: ResponsiveHelper.getFontSize(11), color: Colors.grey[600]),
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
}