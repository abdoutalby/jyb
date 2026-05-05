// modules/reviews/reviews_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jyb_app/core/services/api_service.dart';
import 'package:jyb_app/data/models/api_mappers.dart';
import 'package:jyb_app/data/models/review_model.dart';

class ReviewsController extends GetxController {
  final dynamic restaurantId;
  final dynamic driverId;

  ReviewsController({this.restaurantId, this.driverId}) : super() {
    // If not provided in constructor, try Get.arguments
    if (restaurantId == null && driverId == null && Get.arguments is Map) {
      final args = Get.arguments as Map;
      _restaurantId = args['restaurantId'];
      _driverId = args['driverId'];
    } else {
      _restaurantId = restaurantId;
      _driverId = driverId;
    }
  }

  dynamic _restaurantId;
  dynamic _driverId;

  dynamic get effectiveRestaurantId => _restaurantId;
  dynamic get effectiveDriverId => _driverId;

  var reviews = <ReviewModel>[].obs;
  var isLoading = false.obs;
  var averageRating = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchReviews();
  }

  Future<void> fetchReviews() async {
    isLoading.value = true;
    try {
      String url = '';
      if (effectiveRestaurantId != null) {
        url = '/reviews/restaurant/$effectiveRestaurantId';
      } else if (effectiveDriverId != null) {
        url = '/reviews/driver/$effectiveDriverId';
      } else {
        url = '/reviews/my';
      }

      final response = await ApiService.get(url, query: ApiService.pageable());
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final data = body['data'] ?? body;
        reviews.value = ApiMappers.reviews(data);
        
        if (reviews.isNotEmpty) {
          averageRating.value = reviews.fold(0.0, (sum, item) => sum + item.rating) / reviews.length;
        }
      }
    } catch (e) {
      debugPrint('Error fetching reviews: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> postReview({
    required double rating,
    required String comment,
    dynamic orderId,
  }) async {
    try {
      final response = await ApiService.post('/reviews', {
        'restaurantId': effectiveRestaurantId,
        'driverId': effectiveDriverId,
        'orderId': orderId,
        'rating': rating,
        'comment': comment,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        fetchReviews();
        return true;
      }
    } catch (e) {
      debugPrint('Error posting review: $e');
    }
    return false;
  }
}
