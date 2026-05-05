// data/models/review_model.dart
import 'package:flutter/material.dart';

class ReviewModel {
  final dynamic id;
  final dynamic userId;
  final String userName;
  final String? userAvatar;
  final dynamic restaurantId;
  final dynamic driverId;
  final dynamic orderId;
  final double rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.userAvatar,
    this.restaurantId,
    this.driverId,
    this.orderId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  static List<ReviewModel> getMockReviews() {
    return [
      ReviewModel(
        id: 1,
        userId: 1,
        userName: 'John Doe',
        rating: 5.0,
        comment: 'Excellent food and fast delivery!',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      ReviewModel(
        id: 2,
        userId: 2,
        userName: 'Jane Smith',
        rating: 4.0,
        comment: 'Good burger, but the fries were a bit cold.',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
  }
}
