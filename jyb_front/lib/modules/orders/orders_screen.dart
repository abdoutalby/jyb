// modules/orders/orders_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/modules/orders/orders_controller.dart';
import 'package:jyb_app/data/models/order_model.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import 'package:jyb_app/modules/home/home_controller.dart';
import 'package:jyb_app/widgets/jyb_global_app_widgets.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrdersController>(
      init: OrdersController(),
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'My Orders',
              style: TextStyle(fontSize: ResponsiveHelper.getFontSize(20)),
            ),
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(ResponsiveHelper.getHeight(50)),
              child: _buildFilterTabs(controller),
            ),
          ),
          body: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.filteredOrders.isEmpty) {
              return _buildEmptyOrders(controller);
            }

            return RefreshIndicator(
              onRefresh: controller.refreshOrders,
              color: AppTheme.primaryColor,
              child: ListView.builder(
                padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                itemCount: controller.filteredOrders.length,
                itemBuilder: (context, index) {
                  final order = controller.filteredOrders[index];
                  return _buildOrderCard(order, controller);
                },
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildFilterTabs(OrdersController controller) {
    return Container(
      height: ResponsiveHelper.getHeight(50),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Obx(
        () => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveHelper.getWidth(16),
          ),
          itemCount: controller.filterOptions.length,
          itemBuilder: (context, index) {
            final filter = controller.filterOptions[index];
            final isSelected = controller.selectedFilter.value == filter;
            return GestureDetector(
              onTap: () => controller.setFilter(filter),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveHelper.getWidth(16),
                  vertical: ResponsiveHelper.getHeight(12),
                ),
                margin: EdgeInsets.only(right: ResponsiveHelper.getWidth(8)),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected
                          ? AppTheme.primaryColor
                          : Colors.transparent,
                      width: ResponsiveHelper.getWidth(2),
                    ),
                  ),
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getFontSize(14),
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                    color: isSelected
                        ? AppTheme.primaryColor
                        : Colors.grey[600],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyOrders(OrdersController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Iconsax.receipt_2,
            size: ResponsiveHelper.getWidth(100),
            color: Colors.grey[300],
          ),
          SizedBox(height: ResponsiveHelper.getHeight(16)),
          Text(
            controller.selectedFilter.value == 'All'
                ? 'No Orders Yet'
                : 'No ${controller.selectedFilter.value} Orders',
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(20),
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: ResponsiveHelper.getHeight(8)),
          Text(
            controller.selectedFilter.value == 'All'
                ? 'When you place orders, they will appear here'
                : 'You don\'t have any ${controller.selectedFilter.value.toLowerCase()} orders',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(14),
              color: Colors.grey[500],
            ),
          ),
          SizedBox(height: ResponsiveHelper.getHeight(24)),
          ElevatedButton(
            onPressed: () {
              if (Get.isRegistered<HomeController>()) {
                Get.find<HomeController>().changeTabIndex(0);
              } else {
                Get.offAllNamed('/home');
              }
            },
            style: ElevatedButton.styleFrom(
              fixedSize: Size(
                ResponsiveHelper.getWidth(200),
                ResponsiveHelper.getHeight(50),
              ),
            ),
            child: Text(
              'Start Shopping',
              style: TextStyle(fontSize: ResponsiveHelper.getFontSize(16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order, OrdersController controller) {
    return Container(
      margin: EdgeInsets.only(bottom: ResponsiveHelper.getHeight(20)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => controller.viewOrderDetails(order),
          borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Restaurant Info and Status
              Padding(
                padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                child: Row(
                  children: [
                    Container(
                      width: ResponsiveHelper.getWidth(50),
                      height: ResponsiveHelper.getWidth(50),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          ResponsiveHelper.getWidth(12),
                        ),
                        image: DecorationImage(
                          image: NetworkImage(order.restaurantImage),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(width: ResponsiveHelper.getWidth(12)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.restaurantName,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: ResponsiveHelper.getFontSize(16),
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          SizedBox(height: ResponsiveHelper.getHeight(4)),
                          Text(
                            order.orderNumber,
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(12),
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusBadge(order),
                  ],
                ),
              ),

              // Divider
              Divider(height: 1, color: Colors.grey[100]),

              // Order Info
              Padding(
                padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Iconsax.calendar_1,
                              size: 16,
                              color: AppTheme.textHint,
                            ),
                            SizedBox(width: 8),
                            Text(
                              _formatDate(order.orderDate),
                              style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '\$${order.total.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Iconsax.box, size: 16, color: AppTheme.textHint),
                        SizedBox(width: 8),
                        Text(
                          '${order.itemCount} item${order.itemCount > 1 ? 's' : ''}',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Actions
              Padding(
                padding: EdgeInsets.fromLTRB(
                  ResponsiveHelper.getWidth(16),
                  0,
                  ResponsiveHelper.getWidth(16),
                  ResponsiveHelper.getWidth(16),
                ),
                child: Row(
                  children: [
                    if (order.status == 'Delivered' ||
                        order.status == 'Cancelled')
                      Expanded(
                        child: JybSecondaryButton(
                          height: 40,
                          text: 'Reorder',
                          onPressed: () => controller.reorder(order),
                        ),
                      ),
                    if (order.status == 'Preparing' ||
                        order.status == 'On The Way' ||
                        order.status == 'Accepted') ...[
                      Expanded(
                        child: JybSecondaryButton(
                          height: 40,
                          borderColor: Colors.red,
                          textColor: Colors.red,
                          text: 'Cancel',
                          onPressed: () => controller.cancelOrder(order),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: JybPrimaryButton(
                          height: 40,
                          text: 'Track Order',
                          onPressed: () => controller.viewOrderDetails(order),
                        ),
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
  }

  Widget _buildStatusBadge(OrderModel order) {
    final color = order.getStatusColor();
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveHelper.getWidth(12),
        vertical: ResponsiveHelper.getHeight(6),
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 6),
          Text(
            order.status,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes} minutes ago';
      }
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
