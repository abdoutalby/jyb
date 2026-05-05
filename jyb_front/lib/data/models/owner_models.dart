// data/models/owner_models.dart
class OwnerRestaurantModel {
  final dynamic id;
  final String name;
  final String image;
  final String cuisine;
  final double rating;
  final int totalOrders;
  final double totalRevenue;
  final bool isOpen;
  final String address;
  final String phone;
  final String email;
  final List<String> openingHours;
  final double minOrder;
  final double deliveryFee;

  OwnerRestaurantModel({
    required this.id,
    required this.name,
    required this.image,
    required this.cuisine,
    required this.rating,
    required this.totalOrders,
    required this.totalRevenue,
    required this.isOpen,
    required this.address,
    required this.phone,
    required this.email,
    required this.openingHours,
    required this.minOrder,
    required this.deliveryFee,
  });

  static OwnerRestaurantModel getMockRestaurant() {
    return OwnerRestaurantModel(
      id: 1,
      name: 'Pizza Paradise',
      image: 'https://images.pexels.com/photos/825661/pexels-photo-825661.jpeg?w=400',
      cuisine: 'Italian, Pizza, Fast Food',
      rating: 4.7,
      totalOrders: 1248,
      totalRevenue: 24960.00,
      isOpen: true,
      address: '123 Main Street, Downtown, NY 10001',
      phone: '+1 234-567-8900',
      email: 'contact@pizzaparadise.com',
      openingHours: [
        'Monday - Friday: 10:00 AM - 10:00 PM',
        'Saturday: 11:00 AM - 11:00 PM',
        'Sunday: 11:00 AM - 9:00 PM',
      ],
      minOrder: 10.00,
      deliveryFee: 2.99,
    );
  }
}

class OwnerMenuItemModel {
  final dynamic id;
  final String name;
  final String description;
  final double price;
  final String image;
  final String category;
  final dynamic categoryId;
  final bool isAvailable;
  final bool isVegetarian;
  final int? calories;
  final int? preparationTime;

  OwnerMenuItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.category,
    this.categoryId,
    required this.isAvailable,
    required this.isVegetarian,
    this.calories,
    this.preparationTime,
  });

  static List<OwnerMenuItemModel> getMockMenuItems() {
    return [
      OwnerMenuItemModel(
        id: 1,
        name: 'Margherita Pizza',
        description: 'Fresh mozzarella, tomato sauce, basil leaves',
        price: 12.99,
        image: 'https://images.pexels.com/photos/825661/pexels-photo-825661.jpeg?w=300',
        category: 'Pizza',
        isAvailable: true,
        isVegetarian: true,
        calories: 850,
        preparationTime: 15,
      ),
      OwnerMenuItemModel(
        id: 2,
        name: 'Pepperoni Pizza',
        description: 'Pepperoni, mozzarella, tomato sauce',
        price: 14.99,
        image: 'https://images.pexels.com/photos/315755/pexels-photo-315755.jpeg?w=300',
        category: 'Pizza',
        isAvailable: true,
        isVegetarian: false,
        calories: 920,
        preparationTime: 15,
      ),
      OwnerMenuItemModel(
        id: 3,
        name: 'Chicken Burger',
        description: 'Grilled chicken, lettuce, mayo, cheese',
        price: 9.99,
        image: 'https://images.pexels.com/photos/1639557/pexels-photo-1639557.jpeg?w=300',
        category: 'Burgers',
        isAvailable: true,
        isVegetarian: false,
        calories: 650,
        preparationTime: 10,
      ),
      OwnerMenuItemModel(
        id: 4,
        name: 'Caesar Salad',
        description: 'Romaine lettuce, parmesan, croutons',
        price: 8.99,
        image: 'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?w=300',
        category: 'Salads',
        isAvailable: false,
        isVegetarian: true,
        calories: 350,
        preparationTime: 8,
      ),
      OwnerMenuItemModel(
        id: 5,
        name: 'Pasta Carbonara',
        description: 'Spaghetti, eggs, parmesan, pancetta',
        price: 13.99,
        image: 'https://images.pexels.com/photos/1437267/pexels-photo-1437267.jpeg?w=300',
        category: 'Pasta',
        isAvailable: true,
        isVegetarian: false,
        calories: 780,
        preparationTime: 20,
      ),
    ];
  }
}

class OwnerOrderModel {
  final dynamic id;
  final String orderNumber;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final double total;
  final String status;
  final DateTime orderTime;
  final DateTime? estimatedDelivery;
  final List<OwnerOrderItemModel> items;

  OwnerOrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.customerPhone,
    required this.deliveryAddress,
    required this.total,
    required this.status,
    required this.orderTime,
    this.estimatedDelivery,
    required this.items,
  });

  static List<OwnerOrderModel> getMockOrders() {
    return [
      OwnerOrderModel(
        id: 1,
        orderNumber: '#ORD-2024-001',
        customerName: 'John Smith',
        customerPhone: '+1 234-567-8901',
        deliveryAddress: '123 Main St, Apt 4B, Downtown',
        total: 32.97,
        status: 'pending',
        orderTime: DateTime.now().subtract(const Duration(minutes: 15)),
        estimatedDelivery: DateTime.now().add(const Duration(minutes: 25)),
        items: [
          OwnerOrderItemModel(name: 'Margherita Pizza', quantity: 2, price: 12.99),
          OwnerOrderItemModel(name: 'Garlic Bread', quantity: 1, price: 6.99),
        ],
      ),
      OwnerOrderModel(
        id: 2,
        orderNumber: '#ORD-2024-002',
        customerName: 'Sarah Johnson',
        customerPhone: '+1 234-567-8902',
        deliveryAddress: '456 Oak Ave, Midtown',
        total: 24.98,
        status: 'preparing',
        orderTime: DateTime.now().subtract(const Duration(minutes: 35)),
        estimatedDelivery: DateTime.now().add(const Duration(minutes: 15)),
        items: [
          OwnerOrderItemModel(name: 'Chicken Burger', quantity: 2, price: 9.99),
          OwnerOrderItemModel(name: 'French Fries', quantity: 1, price: 4.99),
        ],
      ),
      OwnerOrderModel(
        id: 3,
        orderNumber: '#ORD-2024-003',
        customerName: 'Mike Wilson',
        customerPhone: '+1 234-567-8903',
        deliveryAddress: '789 Pine Rd, Uptown',
        total: 45.97,
        status: 'delivered',
        orderTime: DateTime.now().subtract(const Duration(hours: 2)),
        items: [
          OwnerOrderItemModel(name: 'California Roll', quantity: 2, price: 14.99),
          OwnerOrderItemModel(name: 'Miso Soup', quantity: 2, price: 4.99),
        ],
      ),
    ];
  }
}

class OwnerOrderItemModel {
  final String name;
  final int quantity;
  final double price;

  OwnerOrderItemModel({
    required this.name,
    required this.quantity,
    required this.price,
  });

  double get total => price * quantity;
}

class OwnerStatsModel {
  final int totalOrders;
  final double totalRevenue;
  final double averageOrderValue;
  final int pendingOrders;
  final double completionRate;
  final double customerRating;

  OwnerStatsModel({
    required this.totalOrders,
    required this.totalRevenue,
    required this.averageOrderValue,
    required this.pendingOrders,
    required this.completionRate,
    required this.customerRating,
  });

  static OwnerStatsModel getMockStats() {
    return OwnerStatsModel(
      totalOrders: 1248,
      totalRevenue: 24960.00,
      averageOrderValue: 20.00,
      pendingOrders: 8,
      completionRate: 98.5,
      customerRating: 4.7,
    );
  }
}
