// modules/driver/driver_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/core/services/api_service.dart';
import 'package:jyb_app/core/routes/app_routes.dart';
import 'package:jyb_app/modules/driver/driver_controller.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import '../../data/models/driver_models.dart';
import 'navigation/in_app_navigation_screen.dart';

class DriverScreen extends StatelessWidget {
  const DriverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DriverController>(
      init: DriverController(),
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Driver Dashboard',
              style: TextStyle(fontSize: ResponsiveHelper.getFontSize(18)),
            ),
            actions: [
              Obx(() => Container(
                margin: EdgeInsets.only(right: ResponsiveHelper.getWidth(8)),
                child: Switch(
                  value: controller.driver.value.isAvailable,
                  onChanged: (_) => controller.toggleAvailability(),
                  activeColor: AppTheme.successColor,
                  inactiveThumbColor: Colors.red,
                  activeTrackColor: AppTheme.successColor.withValues(alpha: 0.5),
                ),
              )),
            ],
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
                  _buildActiveDeliveriesTab(controller),
                  _buildAvailableOrdersTab(controller),
                  _buildHistoryTab(controller),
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
                icon: Icon(Iconsax.truck_fast, size: ResponsiveHelper.getWidth(20)),
                label: 'Active',
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.radar, size: ResponsiveHelper.getWidth(20)),
                label: 'Available',
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.clock, size: ResponsiveHelper.getWidth(20)),
                label: 'History',
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.profile_circle, size: ResponsiveHelper.getWidth(20)),
                label: 'Profile',
              ),
            ],
          )),
        );
      },
    );
  }

  Widget _buildActiveDeliveriesTab(DriverController controller) {
    if (controller.activeDeliveries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.truck_fast, size: ResponsiveHelper.getWidth(80), color: Colors.grey[300]),
            SizedBox(height: ResponsiveHelper.getHeight(16)),
            Text(
              'No Active Deliveries',
              style: TextStyle(
                fontSize: ResponsiveHelper.getFontSize(18),
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: ResponsiveHelper.getHeight(8)),
            Text(
              'When you accept deliveries, they will appear here',
              style: TextStyle(fontSize: ResponsiveHelper.getFontSize(14), color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      itemCount: controller.activeDeliveries.length,
      itemBuilder: (context, index) {
        final delivery = controller.activeDeliveries[index];
        return _buildDeliveryCard(delivery, controller);
      },
    );
  }

  Widget _buildAvailableOrdersTab(DriverController controller) {
    if (controller.availableDeliveries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.radar, size: ResponsiveHelper.getWidth(80), color: Colors.grey[300]),
            SizedBox(height: ResponsiveHelper.getHeight(16)),
            Text(
              'No Available Orders',
              style: TextStyle(
                fontSize: ResponsiveHelper.getFontSize(18),
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: ResponsiveHelper.getHeight(8)),
            Text(
              'Orders ready for pickup will appear here',
              style: TextStyle(fontSize: ResponsiveHelper.getFontSize(14), color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: ResponsiveHelper.getHeight(24)),
            ElevatedButton(
              onPressed: controller.loadData,
              child: const Text('Refresh'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      itemCount: controller.availableDeliveries.length,
      itemBuilder: (context, index) {
        final delivery = controller.availableDeliveries[index];
        return _buildAvailableOrderCard(delivery, controller);
      },
    );
  }

  Widget _buildAvailableOrderCard(DeliveryModel delivery, DriverController controller) {
    return Container(
      margin: EdgeInsets.only(bottom: ResponsiveHelper.getHeight(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: ResponsiveHelper.getWidth(10),
            offset: Offset(0, ResponsiveHelper.getHeight(4)),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  delivery.orderNumber,
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getFontSize(16),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '\$${delivery.deliveryFee.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getFontSize(16),
                    fontWeight: FontWeight.bold,
                    color: AppTheme.successColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: ResponsiveHelper.getHeight(16)),
            _buildModernDetailRow(Iconsax.shop, 'Restaurant', delivery.restaurantName),
            SizedBox(height: ResponsiveHelper.getHeight(8)),
            _buildModernDetailRow(Iconsax.location, 'Pickup', delivery.customerAddress), // Using customer address as placeholder if pickup not detailed
            SizedBox(height: ResponsiveHelper.getHeight(16)),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showAcceptDialog(controller, delivery),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                  ),
                ),
                child: const Text('Claim Order'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryCard(DeliveryModel delivery, DriverController controller) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: EdgeInsets.only(bottom: ResponsiveHelper.getHeight(16)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            delivery.status == 'ASSIGNED' || delivery.status == 'READY'
                ? AppTheme.warningColor.withValues(alpha: 0.05)
                : delivery.status == 'PICKED_UP'
                ? AppTheme.secondaryColor.withValues(alpha: 0.05)
                : Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: ResponsiveHelper.getWidth(10),
            offset: Offset(0, ResponsiveHelper.getHeight(4)),
          ),
        ],
        border: Border.all(
          color: delivery.status == 'ASSIGNED' || delivery.status == 'READY'
              ? AppTheme.warningColor.withValues(alpha: 0.3)
              : Colors.white,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showDeliveryDetailsBottomSheet(controller, delivery),
          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
          child: Padding(
            padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with Status
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveHelper.getWidth(10),
                        vertical: ResponsiveHelper.getHeight(6),
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            delivery.getStatusColor(),
                            delivery.getStatusColor().withValues(alpha: 0.7),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(20)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            delivery.getStatusIcon(),
                            size: ResponsiveHelper.getWidth(14),
                            color: Colors.white,
                          ),
                          SizedBox(width: ResponsiveHelper.getWidth(6)),
                          Text(
                            _getModernStatusText(delivery.status),
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(11),
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveHelper.getWidth(10),
                        vertical: ResponsiveHelper.getHeight(4),
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(20)),
                      ),
                      child: Text(
                        '\$${delivery.deliveryFee.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(16),
                          fontWeight: FontWeight.bold,
                          color: AppTheme.successColor,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: ResponsiveHelper.getHeight(16)),

                // Progress Indicator
                _buildProgressIndicator(delivery.status),

                SizedBox(height: ResponsiveHelper.getHeight(16)),

                // Restaurant & Customer with elegant design
                Row(
                  children: [
                    Container(
                      width: ResponsiveHelper.getWidth(45),
                      height: ResponsiveHelper.getWidth(45),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                        ),
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                      ),
                      child: Icon(Iconsax.shop, color: Colors.white, size: ResponsiveHelper.getWidth(24)),
                    ),
                    SizedBox(width: ResponsiveHelper.getWidth(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            delivery.restaurantName,
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(15),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Pickup • ${delivery.distance} km away',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(11),
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: ResponsiveHelper.getHeight(12)),

                // Delivery line connector
                Row(
                  children: [
                    SizedBox(width: ResponsiveHelper.getWidth(22)),
                    Container(
                      width: ResponsiveHelper.getWidth(2),
                      height: ResponsiveHelper.getHeight(20),
                      color: Colors.grey[300],
                    ),
                  ],
                ),

                SizedBox(height: ResponsiveHelper.getHeight(4)),

                Row(
                  children: [
                    Container(
                      width: ResponsiveHelper.getWidth(45),
                      height: ResponsiveHelper.getWidth(45),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppTheme.successColor, AppTheme.successColor.withValues(alpha: 0.7)],
                        ),
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                      ),
                      child: Icon(Iconsax.profile_circle, color: Colors.white, size: ResponsiveHelper.getWidth(24)),
                    ),
                    SizedBox(width: ResponsiveHelper.getWidth(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            delivery.customerName,
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(15),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Delivery • ${delivery.estimatedTime} min est.',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(11),
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: ResponsiveHelper.getHeight(16)),

                // Action Buttons
                if (delivery.status.toUpperCase() == 'ASSIGNED' || delivery.status.toUpperCase() == 'READY')
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => controller.contactRestaurant(delivery.restaurantPhone),
                          icon: Icon(Iconsax.call, size: ResponsiveHelper.getWidth(18), color: AppTheme.primaryColor),
                          label: Text('Call', style: TextStyle(color: AppTheme.primaryColor)),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: AppTheme.primaryColor),
                            padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(12)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: ResponsiveHelper.getWidth(12)),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _showAcceptDialog(controller, delivery);
                          },
                          icon: Icon(Iconsax.tick_circle, size: ResponsiveHelper.getWidth(18)),
                          label: Text('Accept'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.successColor,
                            padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(12)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                if (delivery.status.toUpperCase() == 'ACCEPTED')
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => controller.contactRestaurant(delivery.restaurantPhone),
                          icon: Icon(Iconsax.call, size: ResponsiveHelper.getWidth(18), color: AppTheme.primaryColor),
                          label: Text('Call', style: TextStyle(color: AppTheme.primaryColor)),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: AppTheme.primaryColor),
                            padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(12)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: ResponsiveHelper.getWidth(12)),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => controller.confirmPickup(delivery),
                          icon: Icon(Iconsax.box, size: ResponsiveHelper.getWidth(18)),
                          label: Text('Picked Up'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.secondaryColor,
                            padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(12)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                if (delivery.status.toUpperCase() == 'PICKED_UP')
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => controller.contactCustomer(delivery.customerPhone),
                          icon: Icon(Iconsax.call, size: ResponsiveHelper.getWidth(18), color: AppTheme.primaryColor),
                          label: Text('Call', style: TextStyle(color: AppTheme.primaryColor)),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: AppTheme.primaryColor),
                            padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(12)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: ResponsiveHelper.getWidth(12)),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _navigateToDestination(controller, delivery),
                          icon: Icon(Iconsax.location, size: ResponsiveHelper.getWidth(18)),
                          label: Text('Navigate'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(12)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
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
      ),
    );
  }

  Widget _buildProgressIndicator(String status) {
    int progress = 0;
    final upperStatus = status.toUpperCase();
    if (upperStatus == 'ASSIGNED' || upperStatus == 'READY') progress = 25;
    if (upperStatus == 'ACCEPTED') progress = 50;
    if (upperStatus == 'PICKED_UP') progress = 75;
    if (upperStatus == 'DELIVERED') progress = 100;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStepIndicator(1, 'Accept', progress >= 25),
            _buildStepIndicator(2, 'Pickup', progress >= 50),
            _buildStepIndicator(3, 'Deliver', progress >= 75),
            _buildStepIndicator(4, 'Complete', progress >= 100),
          ],
        ),
        SizedBox(height: ResponsiveHelper.getHeight(8)),
        ClipRRect(
          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(10)),
          child: LinearProgressIndicator(
            value: progress / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            minHeight: ResponsiveHelper.getHeight(6),
          ),
        ),
      ],
    );
  }

  Widget _buildStepIndicator(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: ResponsiveHelper.getWidth(28),
          height: ResponsiveHelper.getWidth(28),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? AppTheme.primaryColor : Colors.grey[300],
          ),
          child: Icon(
            isActive ? Iconsax.tick_circle : Iconsax.record,
            size: ResponsiveHelper.getWidth(16),
            color: Colors.white,
          ),
        ),
        SizedBox(height: ResponsiveHelper.getHeight(4)),
        Text(
          label,
          style: TextStyle(
            fontSize: ResponsiveHelper.getFontSize(10),
            color: isActive ? AppTheme.primaryColor : Colors.grey[500],
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryTab(DriverController controller) {
    if (controller.completedDeliveries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.clock, size: ResponsiveHelper.getWidth(80), color: Colors.grey[300]),
            SizedBox(height: ResponsiveHelper.getHeight(16)),
            Text(
              'No Delivery History',
              style: TextStyle(
                fontSize: ResponsiveHelper.getFontSize(18),
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: ResponsiveHelper.getHeight(8)),
            Text(
              'Your completed deliveries will appear here',
              style: TextStyle(fontSize: ResponsiveHelper.getFontSize(14), color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      itemCount: controller.completedDeliveries.length,
      itemBuilder: (context, index) {
        final delivery = controller.completedDeliveries[index];
        return Container(
          margin: EdgeInsets.only(bottom: ResponsiveHelper.getHeight(12)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: ResponsiveHelper.getWidth(8),
                offset: Offset(0, ResponsiveHelper.getHeight(2)),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showDeliveryDetailsBottomSheet(controller, delivery),
              borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
              child: Padding(
                padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                child: Row(
                  children: [
                    Container(
                      width: ResponsiveHelper.getWidth(50),
                      height: ResponsiveHelper.getWidth(50),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppTheme.successColor, AppTheme.successColor.withValues(alpha: 0.7)],
                        ),
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                      ),
                      child: Icon(Iconsax.tick_circle, color: Colors.white, size: ResponsiveHelper.getWidth(24)),
                    ),
                    SizedBox(width: ResponsiveHelper.getWidth(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            delivery.orderNumber,
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(16),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: ResponsiveHelper.getHeight(4)),
                          Text(
                            delivery.restaurantName,
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(13),
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: ResponsiveHelper.getHeight(4)),
                          Text(
                            _formatDate(delivery.pickupTime),
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(11),
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '\$${delivery.deliveryFee.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.getFontSize(16),
                            fontWeight: FontWeight.bold,
                            color: AppTheme.successColor,
                          ),
                        ),
                        SizedBox(height: ResponsiveHelper.getHeight(4)),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveHelper.getWidth(8),
                            vertical: ResponsiveHelper.getHeight(4),
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.successColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(20)),
                          ),
                          child: Text(
                            'Completed',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(10),
                              color: AppTheme.successColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileTab(DriverController controller) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      child: Column(
        children: [
          // Profile Header with Modern Design
          Container(
            padding: EdgeInsets.all(ResponsiveHelper.getWidth(24)),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
              ),
              borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(20)),
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: ResponsiveHelper.getWidth(10),
                            offset: Offset(0, ResponsiveHelper.getHeight(4)),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: ResponsiveHelper.getWidth(50),
                        backgroundImage: controller.driver.value.avatarUrl != null
                            ? NetworkImage(controller.driver.value.avatarUrl!)
                            : null,
                        child: controller.driver.value.avatarUrl == null
                            ? Icon(Iconsax.profile_circle, size: ResponsiveHelper.getWidth(50), color: Colors.white)
                            : null,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => _showEditProfileBottomSheet(controller),
                        child: Container(
                          padding: EdgeInsets.all(ResponsiveHelper.getWidth(8)),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: ResponsiveHelper.getWidth(4),
                              ),
                            ],
                          ),
                          child: Icon(
                            Iconsax.edit,
                            size: ResponsiveHelper.getWidth(16),
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: ResponsiveHelper.getHeight(16)),
                Text(
                  controller.driver.value.name,
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getFontSize(22),
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: ResponsiveHelper.getHeight(4)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Iconsax.star, size: ResponsiveHelper.getWidth(18), color: Colors.amber),
                    SizedBox(width: ResponsiveHelper.getWidth(4)),
                    Text(
                      controller.driver.value.rating.toString(),
                      style: TextStyle(
                        fontSize: ResponsiveHelper.getFontSize(16),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: ResponsiveHelper.getWidth(8)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveHelper.getWidth(12),
                        vertical: ResponsiveHelper.getHeight(4),
                      ),
                      decoration: BoxDecoration(
                        color: controller.driver.value.isAvailable
                            ? Colors.white.withValues(alpha: 0.2)
                            : Colors.red.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(20)),
                      ),
                      child: Text(
                        controller.driver.value.isAvailable ? 'Available' : 'Offline',
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(12),
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: ResponsiveHelper.getHeight(20)),

          // Stats Cards with Modern Design
          Row(
            children: [
              Expanded(
                child: _buildModernStatCard(
                  title: 'Today',
                  value: '${controller.stats.value.todayDeliveries}',
                  subtitle: '\$${controller.stats.value.todayEarnings.toStringAsFixed(2)}',
                  icon: Iconsax.calendar,
                  color: AppTheme.primaryColor,
                ),
              ),
              SizedBox(width: ResponsiveHelper.getWidth(12)),
              Expanded(
                child: _buildModernStatCard(
                  title: 'This Week',
                  value: '${controller.stats.value.weeklyDeliveries}',
                  subtitle: '\$${controller.stats.value.weeklyEarnings.toStringAsFixed(2)}',
                  icon: Iconsax.calendar_2,
                  color: AppTheme.secondaryColor,
                ),
              ),
            ],
          ),

          SizedBox(height: ResponsiveHelper.getHeight(12)),

          Row(
            children: [
              Expanded(
                child: _buildModernStatCard(
                  title: 'Total',
                  value: '${controller.stats.value.totalDeliveries}',
                  subtitle: '\$${controller.driver.value.totalEarnings.toStringAsFixed(2)}',
                  icon: Iconsax.chart,
                  color: AppTheme.successColor,
                ),
              ),
              SizedBox(width: ResponsiveHelper.getWidth(12)),
              Expanded(
                child: _buildModernStatCard(
                  title: 'Rating',
                  value: '${controller.stats.value.averageRating}',
                  subtitle: '★ Overall',
                  icon: Iconsax.star,
                  color: Colors.amber,
                  onTap: () {
                    Get.toNamed(
                      AppRoutes.reviews,
                      arguments: {
                        'driverId': controller.driver.value.id,
                        'title': 'My Reviews',
                      },
                    );
                  },
                ),
              ),
            ],
          ),

          SizedBox(height: ResponsiveHelper.getHeight(20)),

          // Vehicle Information Card with Photo
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(20)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: ResponsiveHelper.getWidth(10),
                  offset: Offset(0, ResponsiveHelper.getHeight(4)),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(ResponsiveHelper.getWidth(20)),
                      topRight: Radius.circular(ResponsiveHelper.getWidth(20)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Iconsax.car, color: AppTheme.primaryColor),
                          SizedBox(width: ResponsiveHelper.getWidth(8)),
                          Text(
                            'Vehicle Information',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(16),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => _showEditVehicleBottomSheet(controller),
                        icon: Icon(Iconsax.edit, size: ResponsiveHelper.getWidth(20), color: AppTheme.primaryColor),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                  child: Row(
                    children: [
                      // Vehicle Photo
                      Container(
                        width: ResponsiveHelper.getWidth(80),
                        height: ResponsiveHelper.getWidth(80),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                          ),
                          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryColor.withValues(alpha: 0.3),
                              blurRadius: ResponsiveHelper.getWidth(8),
                              offset: Offset(0, ResponsiveHelper.getHeight(2)),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
                          child: controller.driver.value.vehiclePhoto != null
                              ? Image.network(
                            controller.driver.value.vehiclePhoto!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(Iconsax.car, size: ResponsiveHelper.getWidth(40), color: Colors.white);
                            },
                          )
                              : Icon(Iconsax.car, size: ResponsiveHelper.getWidth(40), color: Colors.white),
                        ),
                      ),
                      SizedBox(width: ResponsiveHelper.getWidth(16)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildModernInfoRow(
                              Iconsax.category,
                              'Vehicle Type',
                              controller.driver.value.vehicleType,
                            ),
                            SizedBox(height: ResponsiveHelper.getHeight(8)),
                            _buildModernInfoRow(
                              Iconsax.ticket,
                              'Vehicle Number',
                              controller.driver.value.vehicleNumber,
                            ),
                            SizedBox(height: ResponsiveHelper.getHeight(8)),
                            _buildModernInfoRow(
                              Iconsax.call,
                              'Phone',
                              controller.driver.value.phone,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: ResponsiveHelper.getHeight(24)),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                await ApiService.removeToken();
                await ApiService.removeRole();
                Get.offAllNamed(AppRoutes.login);
              },
              icon: Icon(Iconsax.logout, size: ResponsiveHelper.getWidth(20), color: Colors.white),
              label: Text(
                'Log Out',
                style: TextStyle(fontSize: ResponsiveHelper.getFontSize(16), fontWeight: FontWeight.bold, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(14)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(14)),
                ),
                elevation: 2,
              ),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getHeight(20)),
        ],
      ),
    );
  }

  Widget _buildModernStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(14)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.1), Colors.white],
        ),
        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(ResponsiveHelper.getWidth(6)),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                ),
                child: Icon(icon, size: ResponsiveHelper.getWidth(16), color: Colors.white),
              ),
              const Spacer(),
              Text(
                title,
                style: TextStyle(
                  fontSize: ResponsiveHelper.getFontSize(11),
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveHelper.getHeight(8)),
          Text(
            value,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(24),
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(11),
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildModernInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: ResponsiveHelper.getWidth(14), color: AppTheme.primaryColor),
        SizedBox(width: ResponsiveHelper.getWidth(8)),
        SizedBox(
          width: ResponsiveHelper.getWidth(85),
          child: Text(
            label,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(12),
              color: Colors.grey[600],
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(13),
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // Bottom Sheet Methods
  void _showDeliveryDetailsBottomSheet(DriverController controller, DeliveryModel delivery) {
    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(ResponsiveHelper.getWidth(20))),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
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
                    'Delivery Details',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(20),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),

                  // Order Info Card
                  Container(
                    padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primaryColor.withValues(alpha: 0.05), Colors.white],
                      ),
                      borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
                      border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              delivery.orderNumber,
                              style: TextStyle(
                                fontSize: ResponsiveHelper.getFontSize(16),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: ResponsiveHelper.getWidth(10),
                                vertical: ResponsiveHelper.getHeight(6),
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [delivery.getStatusColor(), delivery.getStatusColor().withValues(alpha: 0.7)],
                                ),
                                borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(20)),
                              ),
                              child: Text(
                                _getModernStatusText(delivery.status),
                                style: TextStyle(
                                  fontSize: ResponsiveHelper.getFontSize(11),
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: ResponsiveHelper.getHeight(16)),
                        _buildModernDetailRow(Iconsax.shop, 'Restaurant', delivery.restaurantName),
                        SizedBox(height: ResponsiveHelper.getHeight(10)),
                        _buildModernDetailRow(Iconsax.location, 'Restaurant Address', delivery.restaurantAddress),
                        SizedBox(height: ResponsiveHelper.getHeight(16)),
                        Divider(color: Colors.grey[200]),
                        SizedBox(height: ResponsiveHelper.getHeight(12)),
                        _buildModernDetailRow(Iconsax.profile_circle, 'Customer', delivery.customerName),
                        SizedBox(height: ResponsiveHelper.getHeight(10)),
                        _buildModernDetailRow(Iconsax.call, 'Customer Phone', delivery.customerPhone),
                        SizedBox(height: ResponsiveHelper.getHeight(10)),
                        _buildModernDetailRow(Iconsax.location, 'Delivery Address', delivery.customerAddress),
                      ],
                    ),
                  ),

                  SizedBox(height: ResponsiveHelper.getHeight(16)),

                  // Delivery Info Card
                  Container(
                    padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.successColor.withValues(alpha: 0.05), Colors.white],
                      ),
                      borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
                      border: Border.all(color: AppTheme.successColor.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      children: [
                        _buildModernDetailRow(Iconsax.money, 'Delivery Fee', '\$${delivery.deliveryFee.toStringAsFixed(2)}'),
                        SizedBox(height: ResponsiveHelper.getHeight(10)),
                        _buildModernDetailRow(Iconsax.ruler, 'Distance', '${delivery.distance} km'),
                        SizedBox(height: ResponsiveHelper.getHeight(10)),
                        _buildModernDetailRow(Iconsax.timer, 'Est. Time', '${delivery.estimatedTime} min'),
                      ],
                    ),
                  ),

                  SizedBox(height: ResponsiveHelper.getHeight(24)),

                  // Action Buttons
                  if (delivery.status.toUpperCase() == 'ASSIGNED' || delivery.status.toUpperCase() == 'READY')
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _showDeclineDialog(controller, delivery),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.red),
                              padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(12)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                              ),
                            ),
                            child: Text('Decline', style: TextStyle(color: Colors.red)),
                          ),
                        ),
                        SizedBox(width: ResponsiveHelper.getWidth(12)),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              controller.acceptDelivery(delivery);
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.successColor,
                              padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(12)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                              ),
                            ),
                            child: Text('Accept Delivery'),
                          ),
                        ),
                      ],
                    ),

                  if (delivery.status.toUpperCase() == 'ACCEPTED')
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          _showConfirmPickupDialog(controller, delivery);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.secondaryColor,
                          padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(12)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                          ),
                        ),
                        child: Text('Confirm Pickup'),
                      ),
                    ),

                  if (delivery.status.toUpperCase() == 'PICKED_UP')
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          _showConfirmDeliveryDialog(controller, delivery);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.successColor,
                          padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(12)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                          ),
                        ),
                        child: Text('Confirm Delivery'),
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

  Widget _buildModernDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(ResponsiveHelper.getWidth(6)),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
          ),
          child: Icon(icon, size: ResponsiveHelper.getWidth(16), color: AppTheme.primaryColor),
        ),
        SizedBox(width: ResponsiveHelper.getWidth(12)),
        SizedBox(
          width: ResponsiveHelper.getWidth(100),
          child: Text(
            label,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(13),
              color: Colors.grey[600],
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(13),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  void _showEditProfileBottomSheet(DriverController controller) {
    final nameController = TextEditingController(text: controller.driver.value.name);
    final phoneController = TextEditingController(text: controller.driver.value.phone);
    final emailController = TextEditingController(text: controller.driver.value.email);
    final avatarUrlController = TextEditingController(text: controller.driver.value.avatarUrl ?? '');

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
                    'Edit Profile',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(20),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Iconsax.profile_circle, color: AppTheme.primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: phoneController,
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Iconsax.call, color: AppTheme.primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Iconsax.sms, color: AppTheme.primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: avatarUrlController,
                    decoration: InputDecoration(
                      labelText: 'Avatar URL (Optional)',
                      prefixIcon: Icon(Iconsax.image, color: AppTheme.primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(20)),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        controller.updateProfile(
                          name: nameController.text,
                          phone: phoneController.text,
                          email: emailController.text,
                          avatarUrl: avatarUrlController.text.isNotEmpty ? avatarUrlController.text : null,
                        );
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(14)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                        ),
                      ),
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

  void _showEditVehicleBottomSheet(DriverController controller) {
    final vehicleTypeController = TextEditingController(text: controller.driver.value.vehicleType);
    final vehicleNumberController = TextEditingController(text: controller.driver.value.vehicleNumber);
    final vehiclePhotoController = TextEditingController(text: controller.driver.value.vehiclePhoto ?? '');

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
                    'Edit Vehicle Information',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(20),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                  // Vehicle Photo Preview
                  Obx(() => Container(
                    width: double.infinity,
                    height: ResponsiveHelper.getHeight(120),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                      ),
                      borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
                    ),
                    child: controller.driver.value.vehiclePhoto != null || vehiclePhotoController.text.isNotEmpty
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
                      child: Image.network(
                        vehiclePhotoController.text.isNotEmpty
                            ? vehiclePhotoController.text
                            : controller.driver.value.vehiclePhoto!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Iconsax.car, size: ResponsiveHelper.getWidth(40), color: Colors.white),
                                Text('Vehicle Photo', style: TextStyle(color: Colors.white)),
                              ],
                            ),
                          );
                        },
                      ),
                    )
                        : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Iconsax.car, size: ResponsiveHelper.getWidth(40), color: Colors.white),
                          SizedBox(height: ResponsiveHelper.getHeight(8)),
                          Text('Add Vehicle Photo', style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  )),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                  TextField(
                    controller: vehiclePhotoController,
                    decoration: InputDecoration(
                      labelText: 'Vehicle Photo URL',
                      hintText: 'Enter image URL for your vehicle',
                      prefixIcon: Icon(Iconsax.image, color: AppTheme.primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: vehicleTypeController,
                    decoration: InputDecoration(
                      labelText: 'Vehicle Type',
                      hintText: 'e.g., Motorcycle, Car, Scooter',
                      prefixIcon: Icon(Iconsax.category, color: AppTheme.primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(12)),
                  TextField(
                    controller: vehicleNumberController,
                    decoration: InputDecoration(
                      labelText: 'Vehicle Number',
                      hintText: 'License plate number',
                      prefixIcon: Icon(Iconsax.ticket, color: AppTheme.primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(20)),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        controller.updateVehicleInfo(
                          vehicleType: vehicleTypeController.text,
                          vehicleNumber: vehicleNumberController.text,
                          vehiclePhoto: vehiclePhotoController.text.isNotEmpty ? vehiclePhotoController.text : null,
                        );
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(14)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                        ),
                      ),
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

  void _showAcceptDialog(DriverController controller, DeliveryModel delivery) {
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
            const Icon(Iconsax.tick_circle, size: 60, color: AppTheme.successColor),
            const SizedBox(height: 16),
            const Text('Accept Delivery', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Are you sure you want to accept this delivery?'),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: Get.back, child: const Text('Cancel'))),
                const SizedBox(width: 16),
                Expanded(child: ElevatedButton(onPressed: () { Get.back(); controller.acceptDelivery(delivery); }, style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successColor), child: const Text('Accept'))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDeclineDialog(DriverController controller, DeliveryModel delivery) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
        ),
        title: Row(
          children: [
            Icon(Iconsax.close_circle, color: Colors.red),
            SizedBox(width: ResponsiveHelper.getWidth(8)),
            Text('Decline Delivery'),
          ],
        ),
        content: Text('Are you sure you want to decline this delivery?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.declineDelivery(delivery);
              Get.back(); // Close bottom sheet
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Decline'),
          ),
        ],
      ),
    );
  }

  void _showConfirmPickupDialog(DriverController controller, DeliveryModel delivery) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
        ),
        title: Row(
          children: [
            Icon(Iconsax.box, color: AppTheme.secondaryColor),
            SizedBox(width: ResponsiveHelper.getWidth(8)),
            Text('Confirm Pickup'),
          ],
        ),
        content: Text('Have you picked up the order from ${delivery.restaurantName}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Not Yet'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.confirmPickup(delivery);
              Get.back(); // Close bottom sheet
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.secondaryColor,
            ),
            child: Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showConfirmDeliveryDialog(DriverController controller, DeliveryModel delivery) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
        ),
        title: Row(
          children: [
            Icon(Iconsax.tick_circle, color: AppTheme.successColor),
            SizedBox(width: ResponsiveHelper.getWidth(8)),
            Text('Confirm Delivery'),
          ],
        ),
        content: Text('Have you delivered the order to ${delivery.customerName}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Not Yet'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.confirmDelivery(delivery);
              Get.back(); // Close bottom sheet
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
            ),
            child: Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _navigateToDestination(DriverController controller, DeliveryModel delivery) {
    final destinationAddress = controller.getDestinationAddress(delivery);
    final destinationName = controller.getDestinationName(delivery);

    // Use the destination info for navigation
    Get.to(() => InAppNavigationScreen(
      destinationAddress: destinationAddress,
      destinationName: destinationName,
      useTestRoute: false, // Use real address
    ));
  }

  String _getModernStatusText(String status) {
    switch (status.toUpperCase()) {
      case 'READY':
      case 'ASSIGNED':
        return 'New Order';
      case 'ACCEPTED':
        return 'Accepted';
      case 'PICKED_UP':
        return 'On The Way';
      case 'DELIVERED':
        return 'Delivered ✓';
      default:
        return status;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else {
      return '${difference.inDays} days ago';
    }
  }
}
