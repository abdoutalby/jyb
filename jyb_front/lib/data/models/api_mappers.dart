import 'package:jyb_app/data/models/driver_models.dart';
import 'package:jyb_app/data/models/order_model.dart';
import 'package:jyb_app/data/models/owner_models.dart';
import 'package:jyb_app/data/models/review_model.dart';
import 'package:jyb_app/data/models/user_model.dart';

class ApiMappers {
  static const restaurantPlaceholder =
      'https://images.pexels.com/photos/825661/pexels-photo-825661.jpeg?w=400';
  static const foodPlaceholder =
      'https://images.pexels.com/photos/825661/pexels-photo-825661.jpeg?w=300';

  static List<dynamic> pageContent(dynamic data) {
    if (data is Map && data['content'] is List) return data['content'] as List;
    if (data is List) return data;
    return const [];
  }

  static Map<String, dynamic> restaurantMap(dynamic value) {
    final item = _asMap(value);
    return {
      'id': item['id'],
      'name': item['name'] ?? 'Restaurant',
      'image': item['logoUrl'] ?? item['coverImageUrl'] ?? restaurantPlaceholder,
      'coverImage': item['coverImageUrl'] ?? item['logoUrl'] ?? restaurantPlaceholder,
      'cuisine': item['cuisineType'] ?? 'General',
      'rating': _double(item['averageRating'], fallback: 4.5),
      'reviews': _int(item['totalReviews']),
      'deliveryTime': '20-30',
      'minOrder': 10.0,
      'deliveryFee': 1.99,
      'isOpen': item['isOpen'] ?? true,
      'isFavorite': false,
      'distance': 1.0,
      'address': item['address'] ?? '',
      'city': item['city'] ?? '',
      'description': item['description'] ?? '',
      'ownerEmail': item['ownerEmail'] ?? '',
      'openingHours': item['openingHours'] ?? '',
      'latitude': item['latitude'],
      'longitude': item['longitude'],
      'isVerified': item['isVerified'] ?? false,
    };
  }

  static List<Map<String, dynamic>> restaurantMaps(dynamic data) {
    return pageContent(data).map(restaurantMap).toList();
  }

  static List<Map<String, dynamic>> menuFoodMaps({
    required dynamic data,
    required dynamic restaurantId,
    required String restaurantName,
  }) {
    final foods = <Map<String, dynamic>>[];
    for (final rawCategory in data is List ? data : const []) {
      final category = _asMap(rawCategory);
      final items = category['items'] is List ? category['items'] as List : const [];
      for (final rawItem in items) {
        final item = _asMap(rawItem);
        foods.add({
          'id': item['id'],
          'name': item['name'] ?? 'Menu Item',
          'description': item['description'] ?? '',
          'price': _double(item['price'], fallback: 0),
          'image': item['imageUrl'] ?? foodPlaceholder,
          'rating': 4.7,
          'deliveryTime': item['preparationTimeMinutes'] ?? 25,
          'isVegetarian': false,
          'isAvailable': item['isAvailable'] ?? true,
          'restaurant': restaurantName,
          'restaurantName': restaurantName,
          'category': category['categoryName'] ?? item['categoryName'] ?? 'General',
          'categoryId': category['categoryId'] ?? item['categoryId'],
          'restaurantId': restaurantId,
        });
      }
    }
    return foods;
  }

  static UserModel user(dynamic value, {List<AddressModel> addresses = const []}) {
    final data = _asMap(value);
    return UserModel(
      id: data['id'] ?? data['userId'] ?? '',
      name: data['fullName'] ?? data['name'] ?? 'User',
      email: data['email'] ?? '',
      phone: data['phoneNumber'] ?? data['phone'] ?? '',
      avatarUrl: null,
      addresses: addresses,
      savedCards: const [],
      preferences: const {},
    );
  }

  static AddressModel address(dynamic value) {
    final data = _asMap(value);
    return AddressModel(
      id: data['id'] ?? '',
      label: data['label'] ?? 'Address',
      address: data['street'] ?? '',
      city: data['city'] ?? '',
      state: '',
      zipCode: data['postalCode'] ?? '',
      isDefault: data['isDefault'] ?? false,
    );
  }

  static OrderModel order(dynamic value) {
    final data = _asMap(value);
    final items = data['items'] is List ? data['items'] as List : const [];
    final deliveryAddress = [
      data['deliveryStreet'],
      data['deliveryCity'],
      data['deliveryPostalCode'],
    ].where((part) => part != null && part.toString().trim().isNotEmpty).join(', ');

    return OrderModel(
      id: data['id'] ?? '',
      restaurantId: data['restaurantId'],
      orderNumber: '#ORD-${(data['id'] ?? '').toString().take(8).toUpperCase()}',
      status: displayOrderStatus(data['status']?.toString() ?? 'PENDING'),
      total: _double(data['total'], fallback: _double(data['totalAmount'])),
      restaurantName: data['restaurantName'] ?? 'Restaurant',
      restaurantImage: restaurantPlaceholder,
      deliveryAddress: deliveryAddress.isEmpty ? 'Delivery address' : deliveryAddress,
      orderDate: _date(data['createdAt']) ?? DateTime.now(),
      deliveryDate: _date(data['deliveredAt']),
      items: items.map((item) {
        final mapped = _asMap(item);
        return OrderItemModel(
          id: mapped['id'] ?? mapped['menuItemId'] ?? '',
          name: mapped['itemName'] ?? mapped['name'] ?? 'Item',
          price: _double(mapped['unitPrice'], fallback: _double(mapped['price'])),
          quantity: _int(mapped['quantity'], fallback: 1),
          image: foodPlaceholder,
        );
      }).toList(),
      paymentMethod: data['isPaid'] == true ? 'Paid' : 'Cash on Delivery',
      deliveryFee: _double(data['deliveryFee']),
      specialInstructions: data['specialInstructions'],
      driverName: data['driverName'],
      driverPhone: data['driverPhone'],
      driverId: data['driverId'],
    );
  }

  static DriverModel driver(dynamic value) {
    final data = _asMap(value);
    return DriverModel(
      id: data['id'] ?? data['userId'] ?? '',
      name: data['fullName'] ?? 'Driver',
      email: data['email'] ?? '',
      phone: data['phoneNumber'] ?? '',
      avatarUrl: null,
      rating: _double(data['rating'], fallback: 5),
      totalDeliveries: _int(data['totalDeliveries']),
      totalEarnings: _double(data['totalEarnings']),
      todayDeliveries: _int(data['todayDeliveries']),
      todayEarnings: _double(data['todayEarnings']),
      weeklyDeliveries: _int(data['weeklyDeliveries']),
      weeklyEarnings: _double(data['weeklyEarnings']),
      isAvailable: data['isAvailable'] ?? false,
      vehicleType: data['vehicleType'] ?? 'CAR',
      vehicleNumber: data['licenseNumber'] ?? '',
    );
  }

  static DeliveryModel delivery(dynamic value) {
    final data = _asMap(value);
    final items = data['items'] is List ? data['items'] as List : const [];
    final status = data['status']?.toString() ?? 'READY';
    return DeliveryModel(
      id: data['id'] ?? '',
      orderNumber: '#ORD-${(data['id'] ?? '').toString().take(8).toUpperCase()}',
      restaurantName: data['restaurantName'] ?? 'Restaurant',
      restaurantAddress: data['restaurantName'] ?? 'Restaurant',
      restaurantPhone: '',
      customerName: data['customerName'] ?? 'Customer',
      customerAddress: [
        data['deliveryStreet'],
        data['deliveryCity'],
        data['deliveryPostalCode'],
      ].where((part) => part != null && part.toString().isNotEmpty).join(', '),
      customerPhone: '',
      totalAmount: _double(data['total']),
      deliveryFee: _double(data['deliveryFee']),
      distance: 0,
      estimatedTime: 30,
      status: status,
      pickupTime: _date(data['createdAt']) ?? DateTime.now(),
      deliveredTime: _date(data['deliveredAt']),
      items: items.map((item) {
        final mapped = _asMap(item);
        return DeliveryItemModel(
          name: mapped['itemName'] ?? 'Item',
          quantity: _int(mapped['quantity'], fallback: 1),
        );
      }).toList(),
    );
  }

  static OwnerRestaurantModel ownerRestaurant(dynamic value) {
    final data = _asMap(value);
    return OwnerRestaurantModel(
      id: data['id'] ?? '',
      name: data['name'] ?? 'Restaurant',
      image: data['coverImageUrl'] ?? data['logoUrl'] ?? restaurantPlaceholder,
      cuisine: data['cuisineType'] ?? 'General',
      rating: _double(data['averageRating'], fallback: 0),
      totalOrders: 0,
      totalRevenue: 0,
      isOpen: data['isOpen'] ?? false,
      address: data['address'] ?? '',
      phone: '',
      email: data['ownerEmail'] ?? '',
      openingHours: [data['openingHours'] ?? ''],
      minOrder: 0,
      deliveryFee: 0,
    );
  }

  static OwnerMenuItemModel ownerMenuItem(dynamic value, String category) {
    final data = _asMap(value);
    return OwnerMenuItemModel(
      id: data['id'] ?? '',
      name: data['name'] ?? 'Menu Item',
      description: data['description'] ?? '',
      price: _double(data['price']),
      image: data['imageUrl'] ?? foodPlaceholder,
      category: category,
      categoryId: data['categoryId'],
      isAvailable: data['isAvailable'] ?? true,
      isVegetarian: false,
      preparationTime: _int(data['preparationTimeMinutes'], fallback: 15),
    );
  }

  static OwnerOrderModel ownerOrder(dynamic value) {
    final data = _asMap(value);
    final items = data['items'] is List ? data['items'] as List : const [];
    return OwnerOrderModel(
      id: data['id'] ?? '',
      orderNumber: '#ORD-${(data['id'] ?? '').toString().take(8).toUpperCase()}',
      customerName: data['customerName'] ?? 'Customer',
      customerPhone: '',
      deliveryAddress: [
        data['deliveryStreet'],
        data['deliveryCity'],
        data['deliveryPostalCode'],
      ].where((part) => part != null && part.toString().isNotEmpty).join(', '),
      total: _double(data['total']),
      status: (data['status'] ?? 'PENDING').toString().toLowerCase(),
      orderTime: _date(data['createdAt']) ?? DateTime.now(),
      estimatedDelivery: _date(data['estimatedDeliveryAt']),
      items: items.map((item) {
        final mapped = _asMap(item);
        return OwnerOrderItemModel(
          name: mapped['itemName'] ?? 'Item',
          quantity: _int(mapped['quantity'], fallback: 1),
          price: _double(mapped['unitPrice']),
        );
      }).toList(),
    );
  }

  static ReviewModel review(dynamic value) {
    final data = _asMap(value);
    return ReviewModel(
      id: data['id'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? data['userFullName'] ?? 'User',
      userAvatar: data['userAvatarUrl'],
      restaurantId: data['restaurantId'],
      driverId: data['driverId'],
      orderId: data['orderId'],
      rating: _double(data['rating']),
      comment: data['comment'] ?? '',
      createdAt: _date(data['createdAt']) ?? DateTime.now(),
    );
  }

  static List<ReviewModel> reviews(dynamic data) {
    return pageContent(data).map(review).toList();
  }

  static OwnerStatsModel ownerStats(List<OwnerOrderModel> orders, double rating) {
    final delivered = orders.where((order) => order.status == 'delivered').toList();
    final totalRevenue = delivered.fold<double>(0, (sum, order) => sum + order.total);
    final totalOrders = delivered.length;
    return OwnerStatsModel(
      totalOrders: totalOrders,
      totalRevenue: totalRevenue,
      averageOrderValue: totalOrders == 0 ? 0 : totalRevenue / totalOrders,
      pendingOrders: orders.where((order) => order.status == 'pending').length,
      completionRate: orders.isEmpty ? 0 : (totalOrders / orders.length) * 100,
      customerRating: rating,
    );
  }

  static String displayOrderStatus(String status) {
    switch (status) {
      case 'DELIVERED':
        return 'Delivered';
      case 'PICKED_UP':
        return 'On The Way';
      case 'CANCELLED':
        return 'Cancelled';
      case 'ACCEPTED':
        return 'Accepted';
      case 'CONFIRMED':
      case 'PREPARING':
      case 'READY':
        return 'Preparing';
      default:
        return 'Pending';
    }
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    return value is Map<String, dynamic> ? value : Map<String, dynamic>.from(value as Map);
  }

  static double _double(dynamic value, {double fallback = 0}) {
    return value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static int _int(dynamic value, {int fallback = 0}) {
    return value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static DateTime? _date(dynamic value) {
    return value == null ? null : DateTime.tryParse(value.toString());
  }
}

extension _Take on String {
  String take(int count) => length <= count ? this : substring(0, count);
}
