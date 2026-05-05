// data/models/driver_models.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class DriverModel {
  final dynamic id;
  final String name;
  final String email;
  final String phone;
  final String? avatarUrl;
  final double rating;
  final int totalDeliveries;
  final double totalEarnings;
  final int todayDeliveries;
  final double todayEarnings;
  final int weeklyDeliveries;
  final double weeklyEarnings;
  final bool isAvailable;
  final String vehicleType;
  final String vehicleNumber;
  final String? vehiclePhoto;

  DriverModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.avatarUrl,
    required this.rating,
    required this.totalDeliveries,
    required this.totalEarnings,
    this.todayDeliveries = 0,
    this.todayEarnings = 0.0,
    this.weeklyDeliveries = 0,
    this.weeklyEarnings = 0.0,
    required this.isAvailable,
    required this.vehicleType,
    required this.vehicleNumber,
    this.vehiclePhoto,
  });

  static DriverModel getMockDriver() {
    return DriverModel(
      id: 1,
      name: 'Michael Rodriguez',
      email: 'michael.driver@jybfood.com',
      phone: '+1 234-567-8900',
      avatarUrl: 'https://images.pexels.com/photos/2379004/pexels-photo-2379004.jpeg?w=150',
      rating: 4.8,
      totalDeliveries: 342,
      totalEarnings: 5120.50,
      todayDeliveries: 5,
      todayEarnings: 42.50,
      weeklyDeliveries: 32,
      weeklyEarnings: 285.75,
      isAvailable: true,
      vehicleType: 'Motorcycle',
      vehicleNumber: 'NYC-1234',
    );
  }
}

class DeliveryModel {
  final dynamic id;
  final String orderNumber;
  final String restaurantName;
  final String restaurantAddress;
  final String restaurantPhone;
  final String customerName;
  final String customerAddress;
  final String customerPhone;
  final double totalAmount;
  final double deliveryFee;
  final double distance;
  final int estimatedTime;
  final String status;
  final DateTime pickupTime;
  final DateTime? deliveredTime;
  final List<DeliveryItemModel> items;

  DeliveryModel({
    required this.id,
    required this.orderNumber,
    required this.restaurantName,
    required this.restaurantAddress,
    required this.restaurantPhone,
    required this.customerName,
    required this.customerAddress,
    required this.customerPhone,
    required this.totalAmount,
    required this.deliveryFee,
    required this.distance,
    required this.estimatedTime,
    required this.status,
    required this.pickupTime,
    this.deliveredTime,
    required this.items,
  });

  static List<DeliveryModel> getMockDeliveries() {
    return [
      DeliveryModel(
        id: 1,
        orderNumber: '#DEL-2024-001',
        restaurantName: 'Pizza Paradise',
        restaurantAddress: '123 Main Street, Downtown, NY 10001',
        restaurantPhone: '+1 234-567-8900',
        customerName: 'John Smith',
        customerAddress: '456 Oak Avenue, Midtown, NY 10002',
        customerPhone: '+1 234-567-8901',
        totalAmount: 32.97,
        deliveryFee: 4.99,
        distance: 2.3,
        estimatedTime: 15,
        status: 'assigned',
        pickupTime: DateTime.now(),
        items: [
          DeliveryItemModel(name: 'Margherita Pizza', quantity: 2),
          DeliveryItemModel(name: 'Garlic Bread', quantity: 1),
        ],
      ),
      DeliveryModel(
        id: 2,
        orderNumber: '#DEL-2024-002',
        restaurantName: 'Burger House',
        restaurantAddress: '789 Pine Street, Uptown, NY 10003',
        restaurantPhone: '+1 234-567-8902',
        customerName: 'Sarah Johnson',
        customerAddress: '321 Elm Street, Westside, NY 10004',
        customerPhone: '+1 234-567-8903',
        totalAmount: 24.98,
        deliveryFee: 3.99,
        distance: 1.8,
        estimatedTime: 10,
        status: 'picked_up',
        pickupTime: DateTime.now().subtract(const Duration(minutes: 20)),
        items: [
          DeliveryItemModel(name: 'Chicken Burger', quantity: 2),
          DeliveryItemModel(name: 'French Fries', quantity: 1),
        ],
      ),
      DeliveryModel(
        id: 3,
        orderNumber: '#DEL-2024-003',
        restaurantName: 'Sushi Master',
        restaurantAddress: '555 Park Avenue, Eastside, NY 10005',
        restaurantPhone: '+1 234-567-8904',
        customerName: 'Mike Wilson',
        customerAddress: '777 Broadway, Westend, NY 10006',
        customerPhone: '+1 234-567-8905',
        totalAmount: 45.97,
        deliveryFee: 5.99,
        distance: 3.5,
        estimatedTime: 25,
        status: 'delivered',
        pickupTime: DateTime.now().subtract(const Duration(hours: 1)),
        deliveredTime: DateTime.now().subtract(const Duration(minutes: 30)),
        items: [
          DeliveryItemModel(name: 'California Roll', quantity: 2),
          DeliveryItemModel(name: 'Miso Soup', quantity: 2),
        ],
      ),
    ];
  }

  Color getStatusColor() {
    switch (status.toUpperCase()) {
      case 'READY':
      case 'ASSIGNED':
        return Colors.blue;
      case 'ACCEPTED':
        return Colors.indigo;
      case 'PICKED_UP':
        return Colors.orange;
      case 'DELIVERED':
        return Colors.green;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getStatusText() {
    switch (status.toUpperCase()) {
      case 'READY':
      case 'ASSIGNED':
        return 'Waiting for Pickup';
      case 'ACCEPTED':
        return 'Accepted';
      case 'PICKED_UP':
        return 'On The Way';
      case 'DELIVERED':
        return 'Delivered';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return status;
    }
  }

  IconData getStatusIcon() {
    switch (status.toUpperCase()) {
      case 'READY':
      case 'ASSIGNED':
        return Iconsax.clock;
      case 'ACCEPTED':
        return Iconsax.tick_circle;
      case 'PICKED_UP':
        return Iconsax.truck_fast;
      case 'DELIVERED':
        return Iconsax.tick_circle;
      case 'CANCELLED':
        return Iconsax.close_circle;
      default:
        return Icons.info;
    }
  }
}

class DeliveryItemModel {
  final String name;
  final int quantity;

  DeliveryItemModel({
    required this.name,
    required this.quantity,
  });
}

class DriverStatsModel {
  final int todayDeliveries;
  final double todayEarnings;
  final int weeklyDeliveries;
  final double weeklyEarnings;
  final double averageRating;
  final int totalDeliveries;

  DriverStatsModel({
    required this.todayDeliveries,
    required this.todayEarnings,
    required this.weeklyDeliveries,
    required this.weeklyEarnings,
    required this.averageRating,
    required this.totalDeliveries,
  });

  static DriverStatsModel getMockStats() {
    return DriverStatsModel(
      todayDeliveries: 5,
      todayEarnings: 42.50,
      weeklyDeliveries: 32,
      weeklyEarnings: 285.75,
      averageRating: 4.8,
      totalDeliveries: 342,
    );
  }
}
