// data/models/cart_item_model.dart
class CartItemModel {
  final dynamic id;
  final String name;
  final String description;
  final double price;
  final String image;
  final dynamic restaurantId;
  final String restaurantName;
  int quantity;
  final bool isVegetarian;

  CartItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.restaurantId,
    required this.restaurantName,
    this.quantity = 1,
    this.isVegetarian = false,
  });

  double get totalPrice => price * quantity;
}