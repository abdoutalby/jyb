// data/models/order_model.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class OrderModel {
  final dynamic id;
  final dynamic restaurantId;
  final dynamic driverId;
  final String orderNumber;
  final String status;
  final double total;
  final String restaurantName;
  final String restaurantImage;
  final String deliveryAddress;
  final DateTime orderDate;
  final DateTime? deliveryDate;
  final List<OrderItemModel> items;
  final String paymentMethod;
  final double deliveryFee;
  final double? discount;
  final String? specialInstructions;
  final String? driverName;
  final String? driverPhone;
  final String? driverPhoto;

  OrderModel({
    required this.id,
    required this.restaurantId,
    this.driverId,
    required this.orderNumber,
    required this.status,
    required this.total,
    required this.restaurantName,
    required this.restaurantImage,
    required this.deliveryAddress,
    required this.orderDate,
    this.deliveryDate,
    required this.items,
    required this.paymentMethod,
    required this.deliveryFee,
    this.discount,
    this.specialInstructions,
    this.driverName,
    this.driverPhone,
    this.driverPhoto,
  });

  double get subtotal => total - deliveryFee + (discount ?? 0);
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  static List<OrderModel> getMockOrders() {
    return [
      OrderModel(
        id: 1,
        restaurantId: 101,
        orderNumber: '#ORD-2024-001',
        status: 'Delivered',
        total: 32.97,
        restaurantName: 'Pizza Paradise',
        restaurantImage: 'https://images.pexels.com/photos/825661/pexels-photo-825661.jpeg?w=400',
        deliveryAddress: '123 Main St, Apt 4B, Downtown',
        orderDate: DateTime.now().subtract(const Duration(days: 2)),
        deliveryDate: DateTime.now().subtract(const Duration(days: 1)),
        items: [
          OrderItemModel(
            id: 1,
            name: 'Margherita Pizza',
            price: 12.99,
            quantity: 2,
            image: 'https://images.pexels.com/photos/825661/pexels-photo-825661.jpeg?w=300',
          ),
          OrderItemModel(
            id: 2,
            name: 'Garlic Bread',
            price: 6.99,
            quantity: 1,
            image: 'https://images.pexels.com/photos/1653877/pexels-photo-1653877.jpeg?w=300',
          ),
        ],
        paymentMethod: 'Credit Card',
        deliveryFee: 2.99,
      ),
      OrderModel(
        id: 2,
        restaurantId: 102,
        orderNumber: '#ORD-2024-002',
        status: 'Preparing',
        total: 24.98,
        restaurantName: 'Burger House',
        restaurantImage: 'https://images.pexels.com/photos/1639557/pexels-photo-1639557.jpeg?w=400',
        deliveryAddress: '123 Main St, Apt 4B, Downtown',
        orderDate: DateTime.now().subtract(const Duration(hours: 1)),
        items: [
          OrderItemModel(
            id: 3,
            name: 'BBQ Chicken Burger',
            price: 9.99,
            quantity: 2,
            image: 'https://images.pexels.com/photos/1639557/pexels-photo-1639557.jpeg?w=300',
          ),
          OrderItemModel(
            id: 4,
            name: 'French Fries',
            price: 4.99,
            quantity: 1,
            image: 'https://images.pexels.com/photos/1893556/pexels-photo-1893556.jpeg?w=300',
          ),
        ],
        paymentMethod: 'PayPal',
        deliveryFee: 1.99,
      ),
      OrderModel(
        id: 3,
        restaurantId: 103,
        orderNumber: '#ORD-2024-003',
        status: 'On The Way',
        total: 45.97,
        restaurantName: 'Sushi Master',
        restaurantImage: 'https://images.pexels.com/photos/2098085/pexels-photo-2098085.jpeg?w=400',
        deliveryAddress: '123 Main St, Apt 4B, Downtown',
        orderDate: DateTime.now().subtract(const Duration(hours: 3)),
        items: [
          OrderItemModel(
            id: 5,
            name: 'California Roll',
            price: 14.99,
            quantity: 2,
            image: 'https://images.pexels.com/photos/2098085/pexels-photo-2098085.jpeg?w=300',
          ),
          OrderItemModel(
            id: 6,
            name: 'Miso Soup',
            price: 4.99,
            quantity: 2,
            image: 'https://images.pexels.com/photos/2255935/pexels-photo-2255935.jpeg?w=300',
          ),
          OrderItemModel(
            id: 7,
            name: 'Green Tea',
            price: 3.99,
            quantity: 1,
            image: 'https://images.pexels.com/photos/367915/pexels-photo-367915.jpeg?w=300',
          ),
        ],
        paymentMethod: 'Cash on Delivery',
        deliveryFee: 3.99,
        discount: 5.00,
      ),
      OrderModel(
        id: 4,
        restaurantId: 104,
        orderNumber: '#ORD-2024-004',
        status: 'Cancelled',
        total: 18.99,
        restaurantName: 'Green Bowl',
        restaurantImage: 'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?w=400',
        deliveryAddress: '123 Main St, Apt 4B, Downtown',
        orderDate: DateTime.now().subtract(const Duration(days: 5)),
        items: [
          OrderItemModel(
            id: 8,
            name: 'Caesar Salad',
            price: 8.99,
            quantity: 1,
            image: 'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?w=300',
          ),
          OrderItemModel(
            id: 9,
            name: 'Fresh Juice',
            price: 4.99,
            quantity: 2,
            image: 'https://images.pexels.com/photos/367915/pexels-photo-367915.jpeg?w=300',
          ),
        ],
        paymentMethod: 'Credit Card',
        deliveryFee: 1.99,
      ),
    ];
  }

  Color getStatusColor() {
    switch (status) {
      case 'Delivered':
        return Colors.green;
      case 'Preparing':
        return Colors.orange;
      case 'Accepted':
        return Colors.indigo;
      case 'On The Way':
        return Colors.blue;
      case 'Cancelled':
        return Colors.red;
      case 'Pending':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon() {
    switch (status) {
      case 'Delivered':
        return Iconsax.tick_circle;
      case 'Preparing':
        return Iconsax.shop;
      case 'Accepted':
        return Iconsax.truck_fast;
      case 'On The Way':
        return Iconsax.truck_fast;
      case 'Cancelled':
        return Iconsax.close_circle;
      case 'Pending':
        return Iconsax.clock;
      default:
        return Iconsax.clock;
    }
  }
}

class OrderItemModel {
  final dynamic id;
  final String name;
  final double price;
  final int quantity;
  final String image;

  OrderItemModel({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.image,
  });

  double get total => price * quantity;
}
