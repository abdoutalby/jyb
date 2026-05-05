// modules/owner/order_details_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import 'package:jyb_app/modules/owner/owner_controller.dart';
import 'order_details_controller.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ownerController = Get.find<OwnerController>();

    return GetBuilder<OrderDetailsController>(
      init: OrderDetailsController(),
      builder: (controller) {
        if (controller.order.value == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final order = controller.order.value!;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Order Details',
              style: TextStyle(fontSize: ResponsiveHelper.getFontSize(18)),
            ),
            backgroundColor: Colors.white,
            elevation: 1,
            actions: [
              if (order.status != 'delivered' && order.status != 'cancelled')
                IconButton(
                  onPressed: () =>
                      _showCancelDialog(controller, ownerController, order),
                  icon: Icon(Iconsax.close_circle, color: Colors.red),
                  tooltip: 'Cancel Order',
                ),
            ],
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order Info Card
                Container(
                  padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                  decoration: _buildCardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order.orderNumber,
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(18),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: ResponsiveHelper.getWidth(12),
                              vertical: ResponsiveHelper.getHeight(6),
                            ),
                            decoration: BoxDecoration(
                              color: controller.getStatusColor().withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(
                                ResponsiveHelper.getWidth(20),
                              ),
                            ),
                            child: Text(
                              controller.getStatusText(),
                              style: TextStyle(
                                fontSize: ResponsiveHelper.getFontSize(12),
                                color: controller.getStatusColor(),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(16)),
                      _buildInfoRow(
                        Iconsax.profile_circle,
                        'Customer Name',
                        order.customerName,
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(12)),
                      _buildInfoRow(Iconsax.call, 'Phone', order.customerPhone),
                      SizedBox(height: ResponsiveHelper.getHeight(12)),
                      _buildInfoRow(
                        Iconsax.location,
                        'Delivery Address',
                        order.deliveryAddress,
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(12)),
                      _buildInfoRow(
                        Iconsax.clock,
                        'Order Time',
                        controller.formatDateTime(order.orderTime),
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(12)),
                      _buildInfoRow(Iconsax.card, 'Payment Method', "CASH"),
                      if (order.status == 'ready' &&
                          order.estimatedDelivery != null)
                        Column(
                          children: [
                            SizedBox(height: ResponsiveHelper.getHeight(12)),
                            _buildInfoRow(
                              Iconsax.clock,
                              'Est. Delivery',
                              controller.formatDateTime(
                                order.estimatedDelivery!,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                SizedBox(height: ResponsiveHelper.getHeight(16)),

                // Order Items Card
                Container(
                  padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                  decoration: _buildCardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Order Items',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(18),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${order.items.length} items',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(12),
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(16)),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: order.items.length,
                        separatorBuilder: (context, index) =>
                            Divider(height: ResponsiveHelper.getHeight(16)),
                        itemBuilder: (context, index) {
                          final item = order.items[index];
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: TextStyle(
                                        fontSize: ResponsiveHelper.getFontSize(
                                          14,
                                        ),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                'x${item.quantity}',
                                style: TextStyle(
                                  fontSize: ResponsiveHelper.getFontSize(14),
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(width: ResponsiveHelper.getWidth(16)),
                              Text(
                                '\$${(item.price * item.quantity).toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: ResponsiveHelper.getFontSize(14),
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      Divider(height: ResponsiveHelper.getHeight(24)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Subtotal',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(14),
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            '\$${order.total.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(14),
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          top: ResponsiveHelper.getHeight(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Delivery Fee',
                              style: TextStyle(
                                fontSize: ResponsiveHelper.getFontSize(14),
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              '2',
                              style: TextStyle(
                                fontSize: ResponsiveHelper.getFontSize(14),
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(12)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Amount',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(16),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '\$${order.total.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getFontSize(18),
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: ResponsiveHelper.getHeight(16)),

                // Order Status Card with Timeline
                Container(
                  padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                  decoration: _buildCardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order Status',
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(18),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(16)),
                      _buildTimeline(order.status),
                    ],
                  ),
                ),

                SizedBox(height: ResponsiveHelper.getHeight(24)),

                // Action Buttons based on order status
                if (order.status == 'pending')
                  _buildPendingActions(controller, ownerController, order),

                if (order.status == 'preparing')
                  _buildPreparingActions(controller, ownerController, order),

                if (order.status == 'ready')
                  _buildReadyActions(controller, ownerController, order),

                if (order.status == 'delivered') _buildDeliveredInfo(order),

                if (order.status == 'cancelled') _buildCancelledInfo(order),

                SizedBox(height: ResponsiveHelper.getHeight(16)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPendingActions(
    OrderDetailsController controller,
    OwnerController ownerController,
    dynamic order,
  ) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(ResponsiveHelper.getWidth(12)),
          decoration: BoxDecoration(
            color: Colors.orange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
          ),
          child: Row(
            children: [
              Icon(
                Iconsax.clock,
                color: Colors.orange,
                size: ResponsiveHelper.getWidth(20),
              ),
              SizedBox(width: ResponsiveHelper.getWidth(12)),
              Expanded(
                child: Text(
                  'This order is pending. Accept it to start preparing.',
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getFontSize(12),
                    color: Colors.orange[800],
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: ResponsiveHelper.getHeight(16)),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    _showCancelDialog(controller, ownerController, order),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.red),
                  padding: EdgeInsets.symmetric(
                    vertical: ResponsiveHelper.getHeight(12),
                  ),
                ),
                child: Text(
                  'Cancel Order',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),
            SizedBox(width: ResponsiveHelper.getWidth(12)),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _updateOrderStatus(
                  controller,
                  ownerController,
                  order,
                  'preparing',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: EdgeInsets.symmetric(
                    vertical: ResponsiveHelper.getHeight(12),
                  ),
                ),
                child: Text('Accept Order'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPreparingActions(
    OrderDetailsController controller,
    OwnerController ownerController,
    dynamic order,
  ) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(ResponsiveHelper.getWidth(12)),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
          ),
          child: Row(
            children: [
              Icon(
                Iconsax.shop,
                color: Colors.blue,
                size: ResponsiveHelper.getWidth(20),
              ),
              SizedBox(width: ResponsiveHelper.getWidth(12)),
              Expanded(
                child: Text(
                  'Order is being prepared. Mark as ready when done.',
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getFontSize(12),
                    color: Colors.blue[800],
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: ResponsiveHelper.getHeight(16)),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () =>
                _updateOrderStatus(controller, ownerController, order, 'ready'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
              padding: EdgeInsets.symmetric(
                vertical: ResponsiveHelper.getHeight(12),
              ),
            ),
            child: Text('Mark as Ready'),
          ),
        ),
      ],
    );
  }

  Widget _buildReadyActions(
    OrderDetailsController controller,
    OwnerController ownerController,
    dynamic order,
  ) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(ResponsiveHelper.getWidth(12)),
          decoration: BoxDecoration(
            color: Colors.purple.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
          ),
          child: Row(
            children: [
              Icon(
                Iconsax.tick_circle,
                color: Colors.purple,
                size: ResponsiveHelper.getWidth(20),
              ),
              SizedBox(width: ResponsiveHelper.getWidth(12)),
              Expanded(
                child: Text(
                  'Order is ready! Confirm delivery to complete.',
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getFontSize(12),
                    color: Colors.purple[800],
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: ResponsiveHelper.getHeight(16)),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () =>
                _showDeliveryConfirmation(controller, ownerController, order),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: EdgeInsets.symmetric(
                vertical: ResponsiveHelper.getHeight(12),
              ),
            ),
            child: Text('Confirm Delivery'),
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveredInfo(dynamic order) {
    return Container(
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(12)),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
      ),
      child: Row(
        children: [
          Icon(
            Iconsax.tick_circle,
            color: Colors.green,
            size: ResponsiveHelper.getWidth(20),
          ),
          SizedBox(width: ResponsiveHelper.getWidth(12)),
          Expanded(
            child: Text(
              'Order completed on ${_formatDate(order.orderTime)}',
              style: TextStyle(
                fontSize: ResponsiveHelper.getFontSize(12),
                color: Colors.green[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCancelledInfo(dynamic order) {
    return Container(
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(12)),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
      ),
      child: Row(
        children: [
          Icon(
            Iconsax.close_circle,
            color: Colors.red,
            size: ResponsiveHelper.getWidth(20),
          ),
          SizedBox(width: ResponsiveHelper.getWidth(12)),
          Expanded(
            child: Text(
              'This order has been cancelled',
              style: TextStyle(
                fontSize: ResponsiveHelper.getFontSize(12),
                color: Colors.red[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _buildCardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: ResponsiveHelper.getWidth(10),
          offset: Offset(0, ResponsiveHelper.getHeight(2)),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: ResponsiveHelper.getWidth(20),
          color: Colors.grey[600],
        ),
        SizedBox(width: ResponsiveHelper.getWidth(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: ResponsiveHelper.getFontSize(12),
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: ResponsiveHelper.getFontSize(14),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeline(String currentStatus) {
    final List<Map<String, dynamic>> steps = [
      {
        'label': 'Order Placed',
        'status': 'pending',
        'icon': Iconsax.bag_2,
        'description': 'Order received',
      },
      {
        'label': 'Preparing',
        'status': 'preparing',
        'icon': Iconsax.shop,
        'description': 'Being prepared',
      },
      {
        'label': 'Ready',
        'status': 'ready',
        'icon': Iconsax.tick_circle,
        'description': 'Ready for pickup/delivery',
      },
      {
        'label': 'Delivered',
        'status': 'delivered',
        'icon': Iconsax.truck_fast,
        'description': 'Order completed',
      },
    ];

    int currentStepIndex = steps.indexWhere(
      (step) => step['status'] == currentStatus,
    );
    if (currentStepIndex == -1) currentStepIndex = 0;

    return Column(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final isCompleted = index <= currentStepIndex;
        final isCurrent = index == currentStepIndex;

        return Padding(
          padding: EdgeInsets.only(bottom: ResponsiveHelper.getHeight(12)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon and connector line
              Column(
                children: [
                  Container(
                    width: ResponsiveHelper.getWidth(40),
                    height: ResponsiveHelper.getWidth(40),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted
                          ? AppTheme.primaryColor
                          : Colors.grey[200],
                    ),
                    child: Icon(
                      step['icon'],
                      color: isCompleted ? Colors.white : Colors.grey[400],
                      size: ResponsiveHelper.getWidth(20),
                    ),
                  ),
                  if (index < steps.length - 1)
                    Container(
                      width: ResponsiveHelper.getWidth(2),
                      height: ResponsiveHelper.getHeight(30),
                      color: isCompleted
                          ? AppTheme.primaryColor
                          : Colors.grey[200],
                    ),
                ],
              ),
              SizedBox(width: ResponsiveHelper.getWidth(12)),
              // Label and description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step['label'],
                      style: TextStyle(
                        fontSize: ResponsiveHelper.getFontSize(14),
                        fontWeight: isCurrent
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isCompleted ? Colors.black : Colors.grey[500],
                      ),
                    ),
                    SizedBox(height: ResponsiveHelper.getHeight(4)),
                    Text(
                      step['description'],
                      style: TextStyle(
                        fontSize: ResponsiveHelper.getFontSize(12),
                        color: isCompleted
                            ? Colors.grey[600]
                            : Colors.grey[400],
                      ),
                    ),
                    if (isCurrent)
                      Padding(
                        padding: EdgeInsets.only(
                          top: ResponsiveHelper.getHeight(4),
                        ),
                        child: Text(
                          'Current Status',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.getFontSize(11),
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Checkmark for completed steps
              if (isCompleted && !isCurrent)
                Icon(
                  Iconsax.tick_circle,
                  color: Colors.green,
                  size: ResponsiveHelper.getWidth(20),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  void _updateOrderStatus(
    OrderDetailsController controller,
    OwnerController ownerController,
    dynamic order,
    String newStatus,
  ) {
    controller.updateOrderStatus(newStatus);
    ownerController.updateOrderStatus(order, newStatus);
    Get.back();
  }

  void _showCancelDialog(
    OrderDetailsController controller,
    OwnerController ownerController,
    dynamic order,
  ) {
    Get.dialog(
      AlertDialog(
        title: Text('Cancel Order'),
        content: Text(
          'Are you sure you want to cancel order ${order.orderNumber}?',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('No')),
          TextButton(
            onPressed: () {
              Get.back();
              _updateOrderStatus(
                controller,
                ownerController,
                order,
                'cancelled',
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  void _showDeliveryConfirmation(
    OrderDetailsController controller,
    OwnerController ownerController,
    dynamic order,
  ) {
    Get.dialog(
      AlertDialog(
        title: Text('Confirm Delivery'),
        content: Text(
          'Confirm that order ${order.orderNumber} has been delivered to the customer?',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Not Yet')),
          TextButton(
            onPressed: () {
              Get.back();
              _updateOrderStatus(
                controller,
                ownerController,
                order,
                'delivered',
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.green),
            child: Text('Confirm'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
