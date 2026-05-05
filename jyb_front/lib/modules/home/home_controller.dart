// modules/home/home_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/modules/home/items_list_screen.dart';
import 'package:jyb_app/data/models/api_mappers.dart';
import 'package:jyb_app/core/routes/app_routes.dart';
import 'package:jyb_app/modules/home/search_bottom_sheet.dart';
import 'package:jyb_app/core/services/api_service.dart';
import 'package:jyb_app/modules/restaurant/food_details_bottom_sheet.dart';

class HomeController extends GetxController {
  // Current selected index for bottom nav
  var currentIndex = 0.obs;

  // Selected category
  var selectedCategory = 'All'.obs;

  // Loading states
  var isLoading = false.obs;
  var isRefreshing = false.obs;

  // Data lists
  var restaurants = <Map<String, dynamic>>[].obs;
  var featuredFoods = <Map<String, dynamic>>[].obs;
  var popularFoods = <Map<String, dynamic>>[].obs;

  // Search-related variables
  var isSearching = false.obs;
  var searchQuery = ''.obs;
  var searchResults = <Map<String, dynamic>>[].obs;
  var recentSearches = <String>[].obs;

  // Store original unfiltered data for search
  var allRestaurants = <Map<String, dynamic>>[].obs;
  var allFeaturedFoods = <Map<String, dynamic>>[].obs;

  // Filter variables
  var showFilters = false.obs;
  var selectedPriceRange = Rx<RangeValues?>(null);
  var minPrice = 0.0.obs;
  var maxPrice = 50.0.obs;
  var selectedRating = 0.obs;
  var selectedSortBy = 'relevance'.obs;
  var selectedDietary = <String>[].obs;
  var isDeliveryFree = false.obs;
  var isOpenNow = false.obs;

  // Filter options
  final List<Map<String, dynamic>> sortOptions = [
    {'value': 'relevance', 'label': 'Relevance'},
    {'value': 'rating', 'label': 'Highest Rated'},
    {'value': 'price_low', 'label': 'Price: Low to High'},
    {'value': 'price_high', 'label': 'Price: High to Low'},
    {'value': 'distance', 'label': 'Distance: Nearest'},
  ];

  final List<Map<String, dynamic>> dietaryOptions = [
    {'value': 'vegetarian', 'label': 'Vegetarian', 'icon': Iconsax.health},
    {'value': 'vegan', 'label': 'Vegan', 'icon': Iconsax.tree},
    {'value': 'gluten_free', 'label': 'Gluten Free', 'icon': Iconsax.sun},
  ];

  // Categories list
  final List<Map<String, dynamic>> categories = [
    {'name': 'All', 'icon': Iconsax.shop, 'color': 0xFFFF4B2B},
    {'name': 'Pizza', 'icon': Iconsax.reserve, 'color': 0xFFFF6B35},
    {'name': 'Burger', 'icon': Iconsax.reserve, 'color': 0xFF00C853},
    {'name': 'Sushi', 'icon': Iconsax.reserve, 'color': 0xFF2196F3},
    {'name': 'Salad', 'icon': Iconsax.health, 'color': 0xFF4CAF50},
    {'name': 'Dessert', 'icon': Iconsax.reserve, 'color': 0xFFFF9800},
    {'name': 'Drinks', 'icon': Iconsax.cup, 'color': 0xFF9C27B0},
    {'name': 'Noodles', 'icon': Iconsax.reserve, 'color': 0xFF795548},
  ];

  // Banner images
  final List<Map<String, String>> banners = [
    {
      'image':
          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800',
      'title': '50% OFF',
      'subtitle': 'On your first order',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800',
      'title': 'Free Delivery',
      'subtitle': 'On orders above \$50',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1482049016688-2d3e1b311543?w=800',
      'title': 'New Restaurants',
      'subtitle': 'Explore new flavors',
    },
  ];

  @override
  void onInit() {
    super.onInit();
    loadData();
    _loadRecentSearches();
    _initPriceRange();
  }

  void _initPriceRange() {
    minPrice.value = 0.0;
    maxPrice.value = 50.0;
    selectedPriceRange.value = RangeValues(0, 50);
  }

  void loadData() {
    isLoading.value = true;
    _fetchAndCombine();
  }

  Future<void> refreshData() async {
    isRefreshing.value = true;
    await _fetchAndCombine();
    isRefreshing.value = false;
  }

  Future<void> _fetchAndCombine() async {
    try {
      final response = await ApiService.get('/restaurants', query: ApiService.pageable());
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final realRestaurants = ApiMappers.restaurantMaps(
          decoded is Map ? decoded['data'] : decoded,
        );

        restaurants.value = realRestaurants;
        allRestaurants.value = List.from(realRestaurants);

        final List<Map<String, dynamic>> allRealFoods = [];
        for (var rest in realRestaurants) {
          if (rest['id'] != null) {
            final foods = await _fetchMenuItems(
              rest['id'].toString(),
              rest['name']?.toString() ?? 'Restaurant',
            );
            if (foods != null) {
              allRealFoods.addAll(foods);
            }
          }
        }

        featuredFoods.value = allRealFoods;
        allFeaturedFoods.value = List.from(allRealFoods);
        popularFoods.value = allRealFoods.take(5).toList();

        isLoading.value = false;
        return;
      }
    } catch (e) {
      debugPrint('Error fetching restaurants: $e');
    }

    restaurants.clear();
    allRestaurants.clear();
    featuredFoods.clear();
    allFeaturedFoods.clear();
    popularFoods.clear();
    isLoading.value = false;
  }

  Future<List<Map<String, dynamic>>?> _fetchMenuItems(
    String restaurantId,
    String restaurantName,
  ) async {
    try {
      final response = await ApiService.get('/restaurants/$restaurantId/menu');
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        if (body['success'] == true && body['data'] != null) {
          List categoriesData = [];
          if (body['data'] is List) {
            categoriesData = body['data'];
          }
          return ApiMappers.menuFoodMaps(
            data: categoriesData,
            restaurantId: restaurantId,
            restaurantName: restaurantName,
          );
        }
      }
    } catch (e) {
      debugPrint('Error fetching menu items: $e');
    }
    return null;
  }

  // ========== View All Methods ==========

  void viewAllFeatured() {
    Get.to(
      () => ItemsListScreen(
        title: 'Featured Items',
        items: allFeaturedFoods,
        itemType: 'food',
      ),
      transition: Transition.rightToLeft,
    );
  }

  void viewAllPopular() {
    Get.to(
      () => ItemsListScreen(
        title: 'Popular Near You',
        items: popularFoods,
        itemType: 'food',
      ),
      transition: Transition.rightToLeft,
    );
  }

  void viewAllRestaurants() {
    Get.to(
      () => ItemsListScreen(
        title: 'All Restaurants',
        items: allRestaurants,
        itemType: 'restaurant',
      ),
      transition: Transition.rightToLeft,
    );
  }

  void viewItemsByCategory(String category) {
    if (category == 'All') {
      viewAllFeatured();
    } else {
      final filteredItems = allFeaturedFoods
          .where((item) => item['category'] == category)
          .toList();

      Get.to(
        () => ItemsListScreen(
          title: '$category Items',
          items: filteredItems,
          itemType: 'food',
        ),
        transition: Transition.rightToLeft,
      );
    }
  }

  // ========== Search Methods ==========

  void _loadRecentSearches() {
    recentSearches.value = ['Pizza', 'Burger', 'Sushi'];
  }

  void _saveRecentSearch(String query) {
    if (query.trim().isEmpty) return;

    recentSearches.remove(query);
    recentSearches.insert(0, query);

    if (recentSearches.length > 5) {
      recentSearches.removeLast();
    }
  }

  void toggleFilters() {
    showFilters.value = !showFilters.value;
  }

  void resetFilters() {
    selectedPriceRange.value = RangeValues(0, 50);
    minPrice.value = 0;
    maxPrice.value = 50;
    selectedRating.value = 0;
    selectedSortBy.value = 'relevance';
    selectedDietary.clear();
    isDeliveryFree.value = false;
    isOpenNow.value = false;

    if (searchQuery.value.isNotEmpty) {
      performSearch(searchQuery.value);
    }

    Get.snackbar(
      'Filters Reset',
      'All filters have been cleared',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
    );
  }

  void applyFilters() {
    showFilters.value = false;
    if (searchQuery.value.isNotEmpty) {
      performSearch(searchQuery.value);
    }
  }

  void updatePriceRange(RangeValues values) {
    selectedPriceRange.value = values;
    minPrice.value = values.start;
    maxPrice.value = values.end;
  }

  void updateRating(int rating) {
    selectedRating.value = rating;
  }

  void updateSortBy(String sortBy) {
    selectedSortBy.value = sortBy;
  }

  void toggleDietary(String dietary) {
    if (selectedDietary.contains(dietary)) {
      selectedDietary.remove(dietary);
    } else {
      selectedDietary.add(dietary);
    }
  }

  void performSearch(String query) {
    searchQuery.value = query;

    if (query.trim().isEmpty) {
      searchResults.clear();
      return;
    }

    var restaurantResults = allRestaurants.where((restaurant) {
      final name = restaurant['name'].toString().toLowerCase();
      final cuisine = restaurant['cuisine'].toString().toLowerCase();
      final searchLower = query.toLowerCase();
      return name.contains(searchLower) || cuisine.contains(searchLower);
    }).toList();

    var foodResults = allFeaturedFoods.where((food) {
      final name = food['name'].toString().toLowerCase();
      final description = food['description'].toString().toLowerCase();
      final restaurant = food['restaurant'].toString().toLowerCase();
      final searchLower = query.toLowerCase();
      return name.contains(searchLower) ||
          description.contains(searchLower) ||
          restaurant.contains(searchLower);
    }).toList();

    foodResults = foodResults.where((food) {
      final price = food['price'] as double;
      return price >= minPrice.value && price <= maxPrice.value;
    }).toList();

    restaurantResults = restaurantResults.where((restaurant) {
      final minOrder = restaurant['minOrder'] as double;
      return minOrder >= minPrice.value && minOrder <= maxPrice.value;
    }).toList();

    if (selectedRating.value > 0) {
      foodResults = foodResults.where((food) {
        final rating = food['rating'] as double;
        return rating >= selectedRating.value;
      }).toList();

      restaurantResults = restaurantResults.where((restaurant) {
        final rating = restaurant['rating'] as double;
        return rating >= selectedRating.value;
      }).toList();
    }

    if (selectedDietary.isNotEmpty) {
      foodResults = foodResults.where((food) {
        bool matches = true;
        if (selectedDietary.contains('vegetarian') &&
            food['isVegetarian'] != true) {
          matches = false;
        }
        return matches;
      }).toList();
    }

    if (isDeliveryFree.value) {
      restaurantResults = restaurantResults.where((restaurant) {
        return restaurant['deliveryFee'] == 0;
      }).toList();
    }

    if (isOpenNow.value) {
      restaurantResults = restaurantResults.where((restaurant) {
        return restaurant['isOpen'] == true;
      }).toList();
    }

    switch (selectedSortBy.value) {
      case 'rating':
        restaurantResults.sort((a, b) => b['rating'].compareTo(a['rating']));
        foodResults.sort((a, b) => b['rating'].compareTo(a['rating']));
        break;
      case 'price_low':
        foodResults.sort((a, b) => a['price'].compareTo(b['price']));
        restaurantResults.sort(
          (a, b) => a['minOrder'].compareTo(b['minOrder']),
        );
        break;
      case 'price_high':
        foodResults.sort((a, b) => b['price'].compareTo(a['price']));
        restaurantResults.sort(
          (a, b) => b['minOrder'].compareTo(a['minOrder']),
        );
        break;
      case 'distance':
        restaurantResults.sort(
          (a, b) => a['distance'].compareTo(b['distance']),
        );
        break;
      default:
        break;
    }

    final results = <Map<String, dynamic>>[];

    results.addAll(
      restaurantResults.map((r) => {...r, 'searchType': 'restaurant'}),
    );

    results.addAll(foodResults.map((f) => {...f, 'searchType': 'food'}));

    searchResults.value = results;
  }

  void clearSearch() {
    searchQuery.value = '';
    searchResults.clear();
  }

  void onSearchItemTap(Map<String, dynamic> item) {
    _saveRecentSearch(searchQuery.value);

    if (item['searchType'] == 'restaurant') {
      viewRestaurant(item);
    } else {
      viewFoodDetails(item);
    }
  }

  void clearRecentSearches() {
    recentSearches.clear();
    Get.snackbar(
      'Cleared',
      'Recent searches cleared',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
      backgroundColor: Colors.grey,
      colorText: Colors.white,
    );
  }

  String getFilterSummary() {
    List<String> filters = [];

    if (selectedRating.value > 0) {
      filters.add('${selectedRating.value}+ ⭐');
    }
    if (minPrice.value > 0 || maxPrice.value < 50) {
      filters.add('\$${minPrice.value.toInt()}-\$${maxPrice.value.toInt()}');
    }
    if (selectedDietary.isNotEmpty) {
      filters.add('${selectedDietary.length} dietary');
    }
    if (isDeliveryFree.value) {
      filters.add('Free delivery');
    }
    if (isOpenNow.value) {
      filters.add('Open now');
    }

    return filters.isEmpty ? 'No filters' : filters.join(' • ');
  }

  void _loadMockRestaurants() {
    restaurants.clear();
    allRestaurants.clear();
  }

  void _loadMockFeaturedFoods() {
    featuredFoods.clear();
    allFeaturedFoods.clear();
  }

  void _loadMockPopularFoods() {
    popularFoods.clear();
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
    viewItemsByCategory(category);
  }

  void toggleFavorite(int restaurantId) {
    final index = restaurants.indexWhere((r) => r['id'] == restaurantId);
    if (index != -1) {
      restaurants[index]['isFavorite'] = !restaurants[index]['isFavorite'];
      restaurants.refresh();

      final message = restaurants[index]['isFavorite']
          ? 'Added to favorites'
          : 'Removed from favorites';

      Get.snackbar(
        '',
        message,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 1),
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  void changeTabIndex(int index) {
    currentIndex.value = index;
  }

  void viewRestaurant(Map<String, dynamic> restaurant) {
    if (Get.isDialogOpen == true || Get.isBottomSheetOpen == true) {
      Get.back();
    }
    Get.toNamed(
      AppRoutes.restaurant,
      arguments: restaurant,
    );
  }

  void viewFoodDetails(Map<String, dynamic> food) {
    if (Get.isDialogOpen == true || Get.isBottomSheetOpen == true) {
      Get.back();
    }
    Get.bottomSheet(
      FoodDetailsBottomSheet(
        food: food,
        restaurantName: food['restaurantName'] ?? 'Unknown Restaurant',
        restaurantId: food['restaurantId'] ?? 1,
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  // ========== NEW: Bottom Sheet Search Method ==========
  void searchFoods() {
    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SearchBottomSheet(controller: this),
    );
  }

  Widget _buildRatingChip(int rating, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selectedRating.value == rating,
        onSelected: (_) => updateRating(rating),
        avatar: rating > 0
            ? const Icon(Iconsax.star, size: 16, color: Colors.amber)
            : null,
      ),
    );
  }
}
