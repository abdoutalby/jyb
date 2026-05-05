// modules/owner/owner_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/modules/owner/owner_controller.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';

import 'orderdetails/order_details_screen.dart';

class OwnerScreen extends StatelessWidget {
  const OwnerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OwnerController>(
      init: OwnerController(),
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Restaurant Dashboard',
              style: TextStyle(fontSize: ResponsiveHelper.getFontSize(18)),
            ),
          ),
          body: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            return RefreshIndicator(
              onRefresh: controller.refreshData,
              color: AppTheme.primaryColor,
              child: IndexedStack(
                index: controller.selectedTabIndex.value,
                children: [
                  _buildOverviewTab(controller),
                  _buildMenuTab(controller),
                  _buildOrdersTab(controller),
                  _buildAnalyticsTab(controller),
                  _buildProfileTab(controller),
                ],
              ),
            );
          }),
          bottomNavigationBar: Obx(() => BottomNavigationBar(
            currentIndex: controller.selectedTabIndex.value,
            onTap: controller.changeTab,
            selectedItemColor: AppTheme.primaryColor,
            unselectedItemColor: Colors.grey,
            type: BottomNavigationBarType.fixed,
            items: [
              BottomNavigationBarItem(
                icon: Icon(Iconsax.category, size: ResponsiveHelper.getWidth(20)),
                label: 'Overview',
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.shop, size: ResponsiveHelper.getWidth(20)),
                label: 'Menu',
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.bag_2, size: ResponsiveHelper.getWidth(20)),
                label: 'Orders',
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.chart, size: ResponsiveHelper.getWidth(20)),
                label: 'Analytics',
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.user, size: ResponsiveHelper.getWidth(20)),
                label: 'Profile',
              ),
            ],
          )),
        );
      },
    );
  }

  Widget _buildOverviewTab(OwnerController controller) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      child: Column(
        children: [
          // Restaurant Info Card
          Container(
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
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(ResponsiveHelper.getWidth(16)),
                        topRight: Radius.circular(ResponsiveHelper.getWidth(16)),
                      ),
                      child: Image.network(
                        controller.restaurant.value.image,
                        height: ResponsiveHelper.getHeight(150),
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: ResponsiveHelper.getHeight(12),
                      right: ResponsiveHelper.getWidth(12),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveHelper.getWidth(12),
                          vertical: ResponsiveHelper.getHeight(6),
                        ),
                        decoration: BoxDecoration(
                          color: controller.restaurant.value.isOpen ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(20)),
                        ),
                        child: Text(
                          controller.restaurant.value.isOpen ? 'Open' : 'Closed',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: ResponsiveHelper.getFontSize(12),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              controller.restaurant.value.name,
                              style: TextStyle(
                                fontSize: ResponsiveHelper.getFontSize(20),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _showEditRestaurantBottomSheet(controller),
                            icon: Icon(Iconsax.edit, size: ResponsiveHelper.getWidth(20)),
                          ),
                        ],
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(8)),
                      Row(
                        children: [
                          Icon(Iconsax.star, size: ResponsiveHelper.getWidth(16), color: Colors.amber),
                          SizedBox(width: ResponsiveHelper.getWidth(4)),
                          Text(
                            controller.restaurant.value.rating.toString(),
                            style: TextStyle(fontSize: ResponsiveHelper.getFontSize(14)),
                          ),
                          SizedBox(width: ResponsiveHelper.getWidth(12)),
                          Icon(Iconsax.shop, size: ResponsiveHelper.getWidth(16), color: Colors.grey[600]),
                          SizedBox(width: ResponsiveHelper.getWidth(4)),
                          Text(
                            controller.restaurant.value.cuisine,
                            style: TextStyle(fontSize: ResponsiveHelper.getFontSize(14), color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(12)),
                      Row(
                        children: [
                          Icon(Iconsax.location, size: ResponsiveHelper.getWidth(16), color: Colors.grey[600]),
                          SizedBox(width: ResponsiveHelper.getWidth(4)),
                          Expanded(
                            child: Text(
                              controller.restaurant.value.address,
                              style: TextStyle(fontSize: ResponsiveHelper.getFontSize(12), color: Colors.grey[600]),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(12)),
                      Row(
                        children: [
                          Icon(Iconsax.call, size: ResponsiveHelper.getWidth(16), color: Colors.grey[600]),
                          SizedBox(width: ResponsiveHelper.getWidth(4)),
                          Text(
                            controller.restaurant.value.phone,
                            style: TextStyle(fontSize: ResponsiveHelper.getFontSize(12), color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(16)),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: controller.toggleRestaurantStatus,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: controller.restaurant.value.isOpen ? Colors.red : Colors.green,
                          ),
                          child: Text(
                            controller.restaurant.value.isOpen ? 'Close Restaurant' : 'Open Restaurant',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: ResponsiveHelper.getHeight(16)),

          // Stats Cards
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Orders',
                  '${controller.stats.value.totalOrders}',
                  Iconsax.bag_2,
                  Colors.blue,
                ),
              ),
              SizedBox(width: ResponsiveHelper.getWidth(12)),
              Expanded(
                child: _buildStatCard(
                  'Revenue',
                  '\$${controller.stats.value.totalRevenue.toStringAsFixed(0)}',
                  Iconsax.money,
                  Colors.green,
                ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveHelper.getHeight(12)),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Pending Orders',
                  '${controller.stats.value.pendingOrders}',
                  Iconsax.timer,
                  Colors.orange,
                ),
              ),
              SizedBox(width: ResponsiveHelper.getWidth(12)),
              Expanded(
                child: _buildStatCard(
                  'Rating',
                  '${controller.stats.value.customerRating}',
                  Iconsax.star,
                  Colors.amber,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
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
        children: [
          Icon(icon, size: ResponsiveHelper.getWidth(32), color: color),
          SizedBox(height: ResponsiveHelper.getHeight(8)),
          Text(
            value,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(24),
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: ResponsiveHelper.getHeight(4)),
          Text(
            title,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(12),
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTab(OwnerController controller) {
    return Column(
      children: [
        // Category Filter
        Container(
          height: ResponsiveHelper.getHeight(50),
          margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: controller.categories.length,
            itemBuilder: (context, index) {
              final category = controller.categories[index];
              final isSelected = controller.selectedCategory.value == category;
              return GestureDetector(
                onTap: () => controller.filterByCategory(category),
                child: Container(
                  margin: EdgeInsets.only(right: ResponsiveHelper.getWidth(8)),
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveHelper.getWidth(16),
                    vertical: ResponsiveHelper.getHeight(8),
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(20)),
                    border: Border.all(
                      color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      category,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey[600],
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Menu Items List
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.refreshData,
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.getWidth(16)),
              itemCount: controller.menuItems.length,
              itemBuilder: (context, index) {
                final item = controller.menuItems[index];
                return Container(
                  margin: EdgeInsets.only(bottom: ResponsiveHelper.getHeight(12)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: ResponsiveHelper.getWidth(5),
                      ),
                    ],
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      child: Image.network(
                        item.image,
                        width: ResponsiveHelper.getWidth(50),
                        height: ResponsiveHelper.getWidth(50),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: ResponsiveHelper.getWidth(50),
                            height: ResponsiveHelper.getWidth(50),
                            color: Colors.grey[200],
                            child: Icon(Iconsax.shop, color: Colors.grey[400]),
                          );
                        },
                      ),
                    ),
                    title: Text(
                      item.name,
                      style: TextStyle(fontSize: ResponsiveHelper.getFontSize(16)),
                    ),
                    subtitle: Text(
                      '\$${item.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: ResponsiveHelper.getFontSize(14),
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => controller.toggleItemAvailability(item),
                          icon: Icon(
                            item.isAvailable ? Iconsax.eye : Iconsax.eye_slash,
                            color: item.isAvailable ? Colors.green : Colors.red,
                            size: ResponsiveHelper.getWidth(20),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _showEditMenuItemBottomSheet(controller, item),
                          icon: Icon(Iconsax.edit, size: ResponsiveHelper.getWidth(20), color: Colors.blue),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // Add Button
        Container(
          padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
          child: SizedBox(
            width: double.infinity,
            height: ResponsiveHelper.getHeight(50),
            child: ElevatedButton.icon(
              onPressed: () => _showAddMenuItemBottomSheet(controller),
              icon: Icon(Iconsax.add, size: ResponsiveHelper.getWidth(20)),
              label: Text('Add Menu Item'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrdersTab(OwnerController controller) {
    return RefreshIndicator(
      onRefresh: controller.refreshData,
      child: ListView.builder(
        padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        itemCount: controller.orders.length,
        itemBuilder: (context, index) {
          final order = controller.orders[index];
          return Container(
            margin: EdgeInsets.only(bottom: ResponsiveHelper.getHeight(12)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: ResponsiveHelper.getWidth(5),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () =>   Get.to(() => const OrderDetailsScreen(), arguments: order),
                borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                child: Padding(
                  padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              order.orderNumber,
                              style: TextStyle(
                                fontSize: ResponsiveHelper.getFontSize(16),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: ResponsiveHelper.getWidth(8),
                              vertical: ResponsiveHelper.getHeight(4),
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(order.status).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(4)),
                            ),
                            child: Text(
                              _getStatusText(order.status),
                              style: TextStyle(
                                fontSize: ResponsiveHelper.getFontSize(12),
                                color: _getStatusColor(order.status),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(8)),
                      Text(
                        order.customerName,
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(14),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(4)),
                      Text(
                        '${order.items.length} items • \$${order.total.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(12),
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(8)),
                      Text(
                        _formatTime(order.orderTime),
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(12),
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnalyticsTab(OwnerController controller) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      child: Column(
        children: [
          // Revenue Chart (Placeholder)
          Container(
            padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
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
                Text(
                  'Revenue Overview',
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getFontSize(18),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: ResponsiveHelper.getHeight(16)),
                Container(
                  height: ResponsiveHelper.getHeight(200),
                  color: Colors.grey[100],
                  child: Center(
                    child: Text(
                      'Chart Placeholder\nRevenue trends will appear here',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: ResponsiveHelper.getHeight(16)),

          // Popular Items
          Container(
            padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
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
                Text(
                  'Popular Items',
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getFontSize(18),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: ResponsiveHelper.getHeight(16)),
                ...controller.menuItems.take(3).map((item) => Padding(
                  padding: EdgeInsets.only(bottom: ResponsiveHelper.getHeight(12)),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                        child: Image.network(
                          item.image,
                          width: ResponsiveHelper.getWidth(40),
                          height: ResponsiveHelper.getWidth(40),
                          fit: BoxFit.cover,
                        ),
                      ),
                      SizedBox(width: ResponsiveHelper.getWidth(12)),
                      Expanded(
                        child: Text(
                          item.name,
                          style: TextStyle(fontSize: ResponsiveHelper.getFontSize(14)),
                        ),
                      ),
                      Text(
                        '\$${item.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(14),
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Bottom Sheet Methods
  void _showEditRestaurantBottomSheet(OwnerController controller) {
    final nameController = TextEditingController(text: controller.restaurant.value.name);
    final cuisineController = TextEditingController(text: controller.restaurant.value.cuisine);
    final addressController = TextEditingController(text: controller.restaurant.value.address);
    final phoneController = TextEditingController(text: controller.restaurant.value.phone);
    final imageController = TextEditingController(text: controller.restaurant.value.image);

    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(ResponsiveHelper.getWidth(20))),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: ResponsiveHelper.getWidth(16),
                right: ResponsiveHelper.getWidth(16),
                top: ResponsiveHelper.getHeight(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: ResponsiveHelper.getWidth(40),
                      height: ResponsiveHelper.getHeight(4),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(2)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                  Text(
                    'Edit Restaurant',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(20),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Restaurant Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: cuisineController,
                    decoration: InputDecoration(
                      labelText: 'Cuisine Type',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: addressController,
                    decoration: InputDecoration(
                      labelText: 'Address',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: phoneController,
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: imageController,
                    decoration: InputDecoration(
                      labelText: 'Image URL',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(20)),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        controller.updateRestaurant(
                          name: nameController.text,
                          cuisine: cuisineController.text,
                          address: addressController.text,
                          phone: phoneController.text,
                          image: imageController.text,
                        );
                        Navigator.pop(context);
                      },
                      child: Text('Save Changes'),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAddMenuItemBottomSheet(OwnerController controller) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final descriptionController = TextEditingController();
    final imageController = TextEditingController();
    String selectedCategory = controller.categories.first;

    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(ResponsiveHelper.getWidth(20))),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: ResponsiveHelper.getWidth(16),
                right: ResponsiveHelper.getWidth(16),
                top: ResponsiveHelper.getHeight(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: ResponsiveHelper.getWidth(40),
                      height: ResponsiveHelper.getHeight(4),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(2)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                  Text(
                    'Add Menu Item',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(20),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Item Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Price',
                      prefixText: '\$',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                    items: controller.categories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCategory = value!;
                      });
                    },
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: imageController,
                    decoration: InputDecoration(
                      labelText: 'Image URL',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(20)),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        controller.addNewMenuItem(
                          name: nameController.text,
                          price: double.parse(priceController.text),
                          description: descriptionController.text,
                          category: selectedCategory,
                          image: imageController.text,
                        );
                        Navigator.pop(context);
                      },
                      child: Text('Add Item'),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showEditMenuItemBottomSheet(OwnerController controller, dynamic menuItem) {
    final nameController = TextEditingController(text: menuItem.name);
    final priceController = TextEditingController(text: menuItem.price.toString());
    final descriptionController = TextEditingController(text: menuItem.description);
    final imageController = TextEditingController(text: menuItem.image);
    String selectedCategory = menuItem.category;

    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(ResponsiveHelper.getWidth(20))),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: ResponsiveHelper.getWidth(16),
                right: ResponsiveHelper.getWidth(16),
                top: ResponsiveHelper.getHeight(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: ResponsiveHelper.getWidth(40),
                      height: ResponsiveHelper.getHeight(4),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(2)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                  Text(
                    'Edit Menu Item',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(20),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Item Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Price',
                      prefixText: '\$',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                    items: controller.categories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCategory = value!;
                      });
                    },
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: imageController,
                    decoration: InputDecoration(
                      labelText: 'Image URL',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(20)),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            controller.updateMenuItem(
                              menuItem,
                              name: nameController.text,
                              price: double.parse(priceController.text),
                              description: descriptionController.text,
                              category: selectedCategory,
                              image: imageController.text,
                            );
                            Navigator.pop(context);
                          },
                          child: Text('Save Changes'),
                        ),
                      ),
                      SizedBox(width: ResponsiveHelper.getWidth(12)),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            controller.deleteMenuItem(menuItem);
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: Text('Delete'),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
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

  String _getStatusText(String status) {
    switch (status) {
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
        return status;
    }
  }

  Widget _buildProfileTab(OwnerController controller) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      child: Column(
        children: [
          // Profile Header
          Container(
            padding: EdgeInsets.all(ResponsiveHelper.getWidth(20)),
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
            child: Row(
              children: [
                CircleAvatar(
                  radius: ResponsiveHelper.getWidth(40),
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                  child: Icon(
                    Iconsax.user,
                    size: ResponsiveHelper.getWidth(40),
                    color: AppTheme.primaryColor,
                  ),
                ),
                SizedBox(width: ResponsiveHelper.getWidth(16)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.restaurant.value.name,
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(20),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        controller.restaurant.value.email,
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(14),
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: ResponsiveHelper.getHeight(24)),

          // Settings Section
          _buildSettingsGroup('Restaurant Settings', [
            _buildSettingsItem(
              'Restaurant Information',
              Iconsax.shop,
              () => _showEditRestaurantBottomSheet(controller),
            ),
            _buildSettingsItem(
              'Opening Hours',
              Iconsax.clock,
              () {
                // Future implementation: Opening hours editor
                Get.snackbar('Info', 'Opening hours editor coming soon');
              },
            ),
          ]),

          SizedBox(height: ResponsiveHelper.getHeight(16)),

          _buildSettingsGroup('Account', [
            _buildSettingsItem(
              'Logout',
              Iconsax.logout,
              controller.logout,
              isDestructive: true,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSettingsGroup(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: ResponsiveHelper.getWidth(8),
            bottom: ResponsiveHelper.getHeight(8),
          ),
          child: Text(
            title,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
        ),
        Container(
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
            children: items,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsItem(
    String title,
    IconData icon,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : Colors.grey[700],
        size: ResponsiveHelper.getWidth(22),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: ResponsiveHelper.getFontSize(16),
          color: isDestructive ? Colors.red : Colors.black87,
        ),
      ),
      trailing: Icon(
        Iconsax.arrow_right_3,
        size: ResponsiveHelper.getWidth(18),
        color: Colors.grey[400],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} mins ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }
}