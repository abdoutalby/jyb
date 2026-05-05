// modules/restaurant/restaurant_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:jyb_app/data/models/api_mappers.dart';
import 'package:jyb_app/core/services/api_service.dart';

class RestaurantController extends GetxController {
  final Map<String, dynamic> initialRestaurantData;
  RestaurantController({Map<String, dynamic>? initialRestaurantData}) 
    : initialRestaurantData = initialRestaurantData ?? Get.arguments ?? {};

  var restaurant = <String, dynamic>{}.obs;
  var menuItems = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    restaurant.value = initialRestaurantData;
    fetchRestaurantData();
  }

  Future<void> fetchRestaurantData() async {
    isLoading.value = true;
    try {
      await Future.wait([
        fetchRestaurantDetails(),
        fetchRestaurantMenu(),
      ]);
    } catch (e) {
      debugPrint('Error fetching restaurant data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchRestaurantDetails() async {
    final restaurantId = restaurant['id'];
    if (restaurantId == null) return;

    try {
      final response = await ApiService.get('/restaurants/$restaurantId');
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        if (body['success'] == true && body['data'] != null) {
          restaurant.value = {
            ...ApiMappers.restaurantMap(body['data']),
            'isFavorite': restaurant['isFavorite'] ?? false,
          };
          restaurant.refresh();
        }
      }
    } catch (e) {
      debugPrint('Error fetching restaurant details: $e');
    }
  }

  Future<void> fetchRestaurantMenu() async {
    final restaurantId = restaurant['id'];
    if (restaurantId == null) return;

    try {
      final response = await ApiService.get('/restaurants/$restaurantId/menu');
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        if (body['success'] == true && body['data'] != null) {
          List categoriesData = [];
          if (body['data'] is List) {
            categoriesData = body['data'];
          }
          menuItems.value = ApiMappers.menuFoodMaps(
            data: categoriesData,
            restaurantId: restaurantId,
            restaurantName: restaurant['name'] ?? 'Restaurant',
          );
        } else {
          menuItems.clear();
        }
      } else {
        menuItems.clear();
      }
    } catch (e) {
      debugPrint('Error fetching restaurant menu: $e');
      menuItems.clear();
    }
  }

  void toggleFavorite() {
    restaurant['isFavorite'] = !(restaurant['isFavorite'] ?? false);
    restaurant.refresh();
  }
}
