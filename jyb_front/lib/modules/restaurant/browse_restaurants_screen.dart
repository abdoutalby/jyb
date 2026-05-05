// modules/restaurant/browse_restaurants_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/data/models/api_mappers.dart';
import 'package:jyb_app/core/services/api_service.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import 'package:jyb_app/core/routes/app_routes.dart';

class BrowseRestaurantsScreen extends StatefulWidget {
  const BrowseRestaurantsScreen({super.key});

  @override
  State<BrowseRestaurantsScreen> createState() => _BrowseRestaurantsScreenState();
}

class _BrowseRestaurantsScreenState extends State<BrowseRestaurantsScreen> {
  final List<Map<String, dynamic>> _restaurants = [];
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredRestaurants = [];

  @override
  void initState() {
    super.initState();
    _fetchRestaurants();
  }

  Future<void> _fetchRestaurants() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ApiService.get('/restaurants', query: ApiService.pageable());
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final fetched = ApiMappers.restaurantMaps(
          decoded is Map ? decoded['data'] : decoded,
        );

        _restaurants.clear();
        _restaurants.addAll(fetched);
        _applyFilter(_searchController.text);
      }
    } catch (e) {
      debugPrint('Error browsing restaurants: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _applyFilter(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        _filteredRestaurants = List.from(_restaurants);
      });
      return;
    }

    final lowerQuery = query.trim().toLowerCase();
    setState(() {
      _filteredRestaurants = _restaurants.where((rest) {
        final name = (rest['name'] ?? '').toString().toLowerCase();
        final cuisine = (rest['cuisine'] ?? '').toString().toLowerCase();
        return name.contains(lowerQuery) || cuisine.contains(lowerQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Browse Restaurants',
          style: TextStyle(fontSize: ResponsiveHelper.getFontSize(20), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchRestaurants,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
              child: TextField(
                controller: _searchController,
                onChanged: _applyFilter,
                decoration: InputDecoration(
                  hintText: 'Search for restaurants...',
                  prefixIcon: const Icon(Iconsax.search_normal),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: ResponsiveHelper.getWidth(16),
                    vertical: ResponsiveHelper.getHeight(14),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
                  : _filteredRestaurants.isEmpty
                  ? Center(
                child: Text(
                  'No restaurants available',
                  style: TextStyle(fontSize: ResponsiveHelper.getFontSize(14), color: Colors.grey[500]),
                ),
              )
                  : ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.getWidth(16)),
                itemCount: _filteredRestaurants.length,
                itemBuilder: (context, index) {
                  final rest = _filteredRestaurants[index];
                  return GestureDetector(
                    onTap: () {
                      Get.toNamed(
                            AppRoutes.restaurant,
                        arguments: rest,
                      );
                    },
                    child: Container(
                      margin: EdgeInsets.only(bottom: ResponsiveHelper.getHeight(16)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: ResponsiveHelper.getWidth(10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(ResponsiveHelper.getWidth(16)),
                              topRight: Radius.circular(ResponsiveHelper.getWidth(16)),
                            ),
                            child: Stack(
                              children: [
                                Image.network(
                                  rest['image'],
                                  height: ResponsiveHelper.getHeight(130),
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: ResponsiveHelper.getHeight(130),
                                      color: Colors.grey[200],
                                      child: const Icon(Iconsax.shop, color: Colors.grey, size: 40),
                                    );
                                  },
                                ),
                                Positioned(
                                  top: ResponsiveHelper.getHeight(8),
                                  right: ResponsiveHelper.getWidth(8),
                                  child: Container(
                                    padding: EdgeInsets.all(ResponsiveHelper.getWidth(4)),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(4)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Iconsax.star, size: ResponsiveHelper.getWidth(12), color: Colors.amber),
                                        SizedBox(width: ResponsiveHelper.getWidth(2)),
                                        Text(
                                          rest['rating'].toString(),
                                          style: TextStyle(
                                            fontSize: ResponsiveHelper.getFontSize(11),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(ResponsiveHelper.getWidth(12)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rest['name'],
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: ResponsiveHelper.getFontSize(15),
                                  ),
                                ),
                                SizedBox(height: ResponsiveHelper.getHeight(4)),
                                Text(
                                  rest['cuisine'],
                                  style: TextStyle(
                                    fontSize: ResponsiveHelper.getFontSize(12),
                                    color: Colors.grey[600],
                                  ),
                                ),
                                SizedBox(height: ResponsiveHelper.getHeight(8)),
                                Row(
                                  children: [
                                    Icon(Iconsax.clock, size: ResponsiveHelper.getWidth(12), color: Colors.grey[600]),
                                    SizedBox(width: ResponsiveHelper.getWidth(4)),
                                    Text(
                                      rest['deliveryTime'],
                                      style: TextStyle(fontSize: ResponsiveHelper.getFontSize(11), color: Colors.grey[600]),
                                    ),
                                    const Spacer(),
                                    Text(
                                      'Min \$${rest['minOrder']}',
                                      style: TextStyle(fontSize: ResponsiveHelper.getFontSize(11), color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

