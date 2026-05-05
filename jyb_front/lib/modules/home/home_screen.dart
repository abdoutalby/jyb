// modules/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/modules/home/home_controller.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';

// Import screens - create these files if they don't exist
import 'package:jyb_app/modules/cart/cart_screen.dart';
import 'package:jyb_app/modules/orders/orders_screen.dart';
import 'package:jyb_app/modules/profile/profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      init: HomeController(),
      builder: (controller) {
        return Scaffold(
          body: Obx(() {
            // Show different screens based on selected tab
            switch (controller.currentIndex.value) {
              case 0:
                return _buildHomeContent(controller);
              case 1:
                return _buildCartScreen(controller);
              case 2:
                return _buildOrdersScreen(controller);
              case 3:
                return _buildProfileScreen(controller);
              default:
                return _buildHomeContent(controller);
            }
          }),
          bottomNavigationBar: _buildBottomNavigationBar(controller),
          floatingActionButton: Obx(() {
            // Only show FAB on Home screen
            if (controller.currentIndex.value == 0) {
              return _buildCartFAB(controller);
            }
            return const SizedBox.shrink();
          }),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        );
      },
    );
  }

  // Home screen content
  Widget _buildHomeContent(HomeController controller) {
    if (controller.isLoading.value) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppTheme.primaryColor,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.refreshData,
      color: AppTheme.primaryColor,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: Get.height * 0.12,
            floating: true,
            pinned: true,
            backgroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Food Delivery',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: Get.width * 0.04,
                ),
              ),
              centerTitle: false,
              titlePadding: EdgeInsets.only(
                left: Get.width * 0.04,
                bottom: Get.height * 0.02,
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryColor.withValues(alpha: 0.1),
                      AppTheme.secondaryColor.withValues(alpha: 0.1),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _buildSearchBar(controller),
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBannerCarousel(controller),
                SizedBox(height: Get.height * 0.03),
                _buildCategoriesSection(controller),
                SizedBox(height: Get.height * 0.03),
                _buildFeaturedSection(controller),
                SizedBox(height: Get.height * 0.03),
                _buildPopularSection(controller),
                SizedBox(height: Get.height * 0.02),
                _buildSectionHeader(
                  title: 'Popular Restaurants',
                  onViewAll: controller.viewAllRestaurants,
                ),
                SizedBox(height: Get.height * 0.015),
                _buildRestaurantsList(controller),
                SizedBox(height: Get.height * 0.1),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Cart screen
  Widget _buildCartScreen(HomeController controller) {
    return const CartScreen();
  }

  // Orders screen
  Widget _buildOrdersScreen(HomeController controller) {
    return const OrdersScreen();
  }

  // Profile screen
  Widget _buildProfileScreen(HomeController controller) {
    return const ProfileScreen();
  }



  Widget _buildSearchBar(HomeController controller) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Get.width * 0.04,
        vertical: Get.height * 0.01,
      ),
      child: GestureDetector(
        onTap: controller.searchFoods,
        child: Container(
          height: Get.height * 0.06,
          padding: EdgeInsets.symmetric(horizontal: Get.width * 0.04),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(Get.width * 0.03),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: Get.width * 0.025,
                offset: Offset(0, Get.height * 0.002),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(Iconsax.search_normal, color: Colors.grey, size: Get.width * 0.05),
              SizedBox(width: Get.width * 0.03),
              Expanded(
                child: Text(
                  'Search for restaurants or dishes...',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: Get.width * 0.035,
                  ),
                ),
              ),
              Container(
                width: 1,
                height: Get.height * 0.04,
                color: Colors.grey[200],
              ),
              SizedBox(width: Get.width * 0.03),
              Icon(Iconsax.setting_4, color: AppTheme.primaryColor, size: Get.width * 0.05),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBannerCarousel(HomeController controller) {
    return SizedBox(
      height: Get.height * 0.22,
      child: PageView.builder(
        itemCount: controller.banners.length,
        controller: PageController(viewportFraction: 0.9),
        itemBuilder: (context, index) {
          final banner = controller.banners[index];
          return Container(
            margin: EdgeInsets.symmetric(horizontal: Get.width * 0.02),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Get.width * 0.04),
              image: DecorationImage(
                image: NetworkImage(banner['image']!),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Get.width * 0.04),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.black.withValues(alpha: 0.6),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(Get.width * 0.04),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      banner['title']!,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: Get.width * 0.06,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: Get.height * 0.005),
                    Text(
                      banner['subtitle']!,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: Get.width * 0.035,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoriesSection(HomeController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Get.width * 0.04),
          child: Text(
            'Categories',
            style: TextStyle(
              fontSize: Get.width * 0.045,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(height: Get.height * 0.015),
        SizedBox(
          height: Get.height * 0.12,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: Get.width * 0.03),
            itemCount: controller.categories.length,
            itemBuilder: (context, index) {
              final category = controller.categories[index];
              final isSelected = controller.selectedCategory.value == category['name'];
              return _buildCategoryItem(category, isSelected, controller);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem(Map<String, dynamic> category, bool isSelected, HomeController controller) {
    return GestureDetector(
      onTap: () => controller.selectCategory(category['name']),
      child: Container(
        width: Get.width * 0.18,
        margin: EdgeInsets.symmetric(horizontal: Get.width * 0.01),
        child: Column(
          children: [
            Container(
              height: Get.width * 0.12,
              width: Get.width * 0.12,
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryColor : Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: Get.width * 0.02,
                    offset: Offset(0, Get.height * 0.002),
                  ),
                ],
              ),
              child: Icon(
                category['icon'],
                color: isSelected ? Colors.white : Color(category['color']),
                size: Get.width * 0.07,
              ),
            ),
            SizedBox(height: Get.height * 0.008),
            Text(
              category['name'],
              style: TextStyle(
                fontSize: Get.width * 0.028,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppTheme.primaryColor : Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedSection(HomeController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Get.width * 0.04),
          child: Text(
            'Featured Items',
            style: TextStyle(
              fontSize: Get.width * 0.045,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(height: Get.height * 0.015),
        if (controller.featuredFoods.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Get.width * 0.04),
            child: Text(
              'No featured items available',
              style: TextStyle(color: Colors.grey[500], fontSize: Get.width * 0.035),
            ),
          )
        else
          SizedBox(
            height: Get.height * 0.28,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: Get.width * 0.03),
              itemCount: controller.featuredFoods.length,
              itemBuilder: (context, index) {
                final food = controller.featuredFoods[index];
                return _buildFoodCard(food, controller);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildFoodCard(Map<String, dynamic> food, HomeController controller) {
    return Container(
      width: Get.width * 0.7,
      margin: EdgeInsets.symmetric(horizontal: Get.width * 0.015),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Get.width * 0.04),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: Get.width * 0.025,
            offset: Offset(0, Get.height * 0.002),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(Get.width * 0.04),
              topRight: Radius.circular(Get.width * 0.04),
            ),
            child: Stack(
              children: [
                Image.network(
                  food['image'],
                  height: Get.height * 0.15,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: Get.height * 0.15,
                      color: Colors.grey[200],
                      child: Icon(Iconsax.danger, color: Colors.grey[400]),
                    );
                  },
                ),
                if (food['isVegetarian'] == true)
                  Positioned(
                    top: Get.height * 0.01,
                    left: Get.width * 0.02,
                    child: Container(
                      padding: EdgeInsets.all(Get.width * 0.01),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(Get.width * 0.01),
                      ),
                      child: Icon(
                        Iconsax.health,
                        size: Get.width * 0.03,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(Get.width * 0.025),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        food['name'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: Get.width * 0.035,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: Get.height * 0.005),
                      Text(
                        food['restaurant'],
                        style: TextStyle(
                          fontSize: Get.width * 0.028,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: Get.height * 0.008),
                      Row(
                        children: [
                          Icon(Iconsax.star, size: Get.width * 0.035, color: Colors.amber),
                          SizedBox(width: Get.width * 0.01),
                          Text(
                            food['rating'].toString(),
                            style: TextStyle(
                              fontSize: Get.width * 0.03,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: Get.width * 0.02),
                          Icon(Iconsax.clock, size: Get.width * 0.03, color: Colors.grey),
                          SizedBox(width: Get.width * 0.01),
                          Text(
                            '${food['deliveryTime']} min',
                            style: TextStyle(
                              fontSize: Get.width * 0.028,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${food['price'].toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: Get.width * 0.04,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => controller.viewFoodDetails(food),
                        child: Container(
                          padding: EdgeInsets.all(Get.width * 0.01),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor,
                            borderRadius: BorderRadius.circular(Get.width * 0.02),
                          ),
                          child: Icon(
                            Iconsax.add,
                            size: Get.width * 0.04,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularSection(HomeController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'Popular Near You',
          onViewAll: controller.viewAllPopular,
        ),
        SizedBox(height: Get.height * 0.015),
        if (controller.popularFoods.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Get.width * 0.04),
            child: Text(
              'No popular items available',
              style: TextStyle(color: Colors.grey[500], fontSize: Get.width * 0.035),
            ),
          )
        else
          SizedBox(
            height: Get.height * 0.26,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: Get.width * 0.03),
              itemCount: controller.popularFoods.length,
              itemBuilder: (context, index) {
                final food = controller.popularFoods[index];
                return _buildPopularFoodCard(food, controller);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildPopularFoodCard(Map<String, dynamic> food, HomeController controller) {
    return Container(
      width: Get.width * 0.42,
      margin: EdgeInsets.symmetric(horizontal: Get.width * 0.015),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Get.width * 0.04),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: Get.width * 0.025,
            offset: Offset(0, Get.height * 0.002),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(Get.width * 0.04),
              topRight: Radius.circular(Get.width * 0.04),
            ),
            child: Stack(
              children: [
                Image.network(
                  food['image'],
                  height: Get.height * 0.14,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: Get.height * 0.14,
                      color: Colors.grey[200],
                      child: Icon(Iconsax.danger, color: Colors.grey[400]),
                    );
                  },
                ),
                Positioned(
                  bottom: Get.height * 0.008,
                  right: Get.width * 0.02,
                  child: GestureDetector(
                    onTap: () => controller.viewFoodDetails(food),
                    child: Container(
                      padding: EdgeInsets.all(Get.width * 0.015),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(Get.width * 0.05),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: Get.width * 0.01,
                          ),
                        ],
                      ),
                      child: Icon(
                        Iconsax.shopping_cart,
                        size: Get.width * 0.04,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(Get.width * 0.025),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  food['name'],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: Get.width * 0.032,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: Get.height * 0.002),
                Text(
                  food['restaurant'],
                  style: TextStyle(
                    fontSize: Get.width * 0.026,
                    color: Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: Get.height * 0.004),
                Row(
                  children: [
                    Icon(Iconsax.star, size: Get.width * 0.028, color: Colors.amber),
                    SizedBox(width: Get.width * 0.005),
                    Text(
                      food['rating'].toString(),
                      style: TextStyle(fontSize: Get.width * 0.026),
                    ),
                    SizedBox(width: Get.width * 0.015),
                    Icon(Iconsax.clock, size: Get.width * 0.028, color: Colors.grey),
                    SizedBox(width: Get.width * 0.005),
                    Expanded(
                      child: Text(
                        '${food['deliveryTime']} min',
                        style: TextStyle(fontSize: Get.width * 0.026, color: Colors.grey[600]),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: Get.height * 0.004),
                Text(
                  '\$${food['price'].toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: Get.width * 0.034,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestaurantsList(HomeController controller) {
    if (controller.restaurants.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: Get.width * 0.04),
        child: Text(
          'No restaurants available',
          style: TextStyle(color: Colors.grey[500], fontSize: Get.width * 0.035),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: Get.width * 0.04),
      itemCount: controller.restaurants.length,
      itemBuilder: (context, index) {
        final restaurant = controller.restaurants[index];
        return Padding(
          padding: EdgeInsets.only(bottom: Get.height * 0.015),
          child: _buildRestaurantCard(restaurant, controller),
        );
      },
    );
  }

  Widget _buildRestaurantCard(Map<String, dynamic> restaurant, HomeController controller) {
    return GestureDetector(
      onTap: () => controller.viewRestaurant(restaurant),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Get.width * 0.04),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: Get.width * 0.025,
              offset: Offset(0, Get.height * 0.002),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(Get.width * 0.03),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(Get.width * 0.03),
                child: Image.network(
                  restaurant['image'],
                  width: Get.width * 0.2,
                  height: Get.width * 0.2,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: Get.width * 0.2,
                      height: Get.width * 0.2,
                      color: Colors.grey[200],
                      child: Icon(Iconsax.shop, color: Colors.grey[400]),
                    );
                  },
                ),
              ),
              SizedBox(width: Get.width * 0.03),
              Expanded(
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
                              fontSize: Get.width * 0.04,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => controller.toggleFavorite(restaurant['id']),
                          child: Icon(
                            restaurant['isFavorite']
                                ? Iconsax.heart
                                : Iconsax.heart,
                            color: restaurant['isFavorite']
                                ? Colors.red
                                : Colors.grey,
                            size: Get.width * 0.05,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Get.height * 0.005),
                    Text(
                      restaurant['cuisine'],
                      style: TextStyle(
                        fontSize: Get.width * 0.03,
                        color: Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: Get.height * 0.008),
                    Wrap(
                      spacing: Get.width * 0.02,
                      runSpacing: Get.height * 0.005,
                      children: [
                        _buildInfoChip(Iconsax.star, restaurant['rating'].toString(), Colors.amber),
                        _buildInfoChip(Iconsax.clock, '${restaurant['deliveryTime']} min', null),
                        _buildInfoChip(Iconsax.money, 'Min \$${restaurant['minOrder']}', null),
                      ],
                    ),
                    SizedBox(height: Get.height * 0.008),
                    Wrap(
                      spacing: Get.width * 0.02,
                      runSpacing: Get.height * 0.005,
                      children: [
                        if (restaurant['isOpen'])
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: Get.width * 0.02,
                              vertical: Get.height * 0.003,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(Get.width * 0.01),
                            ),
                            child: Text(
                              'Open',
                              style: TextStyle(
                                fontSize: Get.width * 0.025,
                                color: Colors.green,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          )
                        else
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: Get.width * 0.02,
                              vertical: Get.height * 0.003,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(Get.width * 0.01),
                            ),
                            child: Text(
                              'Closed',
                              style: TextStyle(
                                fontSize: Get.width * 0.025,
                                color: Colors.red,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        _buildInfoChip(Iconsax.location, '${restaurant['distance']} km', null),
                        _buildInfoChip(Iconsax.truck_fast, '\$${restaurant['deliveryFee'].toStringAsFixed(2)}', null),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color? iconColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: Get.width * 0.03, color: iconColor ?? Colors.grey[600]),
        SizedBox(width: Get.width * 0.01),
        Text(
          label,
          style: TextStyle(
            fontSize: Get.width * 0.028,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onViewAll,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Get.width * 0.04),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: Get.width * 0.045,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextButton(
            onPressed: onViewAll,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
            ),
            child: Text(
              'View All',
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w500,
                fontSize: Get.width * 0.035,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar(HomeController controller) {
    return Obx(
          () => BottomNavigationBar(
        currentIndex: controller.currentIndex.value,
        onTap: (index) {
          controller.changeTabIndex(index);
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Iconsax.home),
            activeIcon: Icon(Iconsax.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.shopping_cart),
            activeIcon: Icon(Iconsax.shopping_cart),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.receipt_2),
            activeIcon: Icon(Iconsax.receipt_2),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.profile_circle),
            activeIcon: Icon(Iconsax.profile_circle),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildCartFAB(HomeController controller) {
    return FloatingActionButton(
      onPressed: () {
        controller.changeTabIndex(1); // Navigate to cart tab
      },
      backgroundColor: AppTheme.primaryColor,
      mini: true,
      child: Icon(Iconsax.shopping_cart, color: Colors.white, size: Get.width * 0.05),
    );
  }
}