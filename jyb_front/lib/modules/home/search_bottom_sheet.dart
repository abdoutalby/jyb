// modules/home/search_bottom_sheet.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import 'package:jyb_app/modules/home/home_controller.dart';

class SearchBottomSheet extends StatefulWidget {
  final HomeController controller;

  const SearchBottomSheet({
    super.key,
    required this.controller,
  });

  @override
  State<SearchBottomSheet> createState() => _SearchBottomSheetState();
}

class _SearchBottomSheetState extends State<SearchBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ResponsiveHelper.getHeight(650),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(ResponsiveHelper.getWidth(20)),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: EdgeInsets.only(top: ResponsiveHelper.getHeight(12)),
            width: ResponsiveHelper.getWidth(40),
            height: ResponsiveHelper.getHeight(4),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(2)),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Search',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(20),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: Icon(Iconsax.close_square, size: ResponsiveHelper.getWidth(24)),
                ),
              ],
            ),
          ),

          // Search Input
          Padding(
            padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.getWidth(16)),
            child: TextField(
              controller: _searchController,
              focusNode: _focusNode,
              onChanged: (value) => widget.controller.performSearch(value),
              decoration: InputDecoration(
                hintText: 'Search restaurants or foods...',
                prefixIcon: Icon(Iconsax.search_normal, size: ResponsiveHelper.getWidth(20)),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: Icon(Iconsax.close_circle, size: ResponsiveHelper.getWidth(18)),
                  onPressed: () {
                    _searchController.clear();
                    widget.controller.clearSearch();
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                ),
                contentPadding: EdgeInsets.symmetric(
                  vertical: ResponsiveHelper.getHeight(12),
                  horizontal: ResponsiveHelper.getWidth(16),
                ),
              ),
            ),
          ),

          // Filter button and chips
          Padding(
            padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
            child: Column(
              children: [
                // Filter button
                GestureDetector(
                  onTap: () => widget.controller.toggleFilters(),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveHelper.getWidth(16),
                      vertical: ResponsiveHelper.getHeight(10),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(30)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Iconsax.setting_4,
                          size: ResponsiveHelper.getWidth(18),
                          color: AppTheme.primaryColor,
                        ),
                        SizedBox(width: ResponsiveHelper.getWidth(8)),
                        Text(
                          'Filters',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.getFontSize(14),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Obx(() {
                          final filterCount = widget.controller.selectedRating.value > 0 ? 1 : 0 +
                              (widget.controller.selectedDietary.isNotEmpty ? 1 : 0) +
                              (widget.controller.isDeliveryFree.value ? 1 : 0) +
                              (widget.controller.isOpenNow.value ? 1 : 0);

                          if (filterCount > 0) {
                            return Container(
                              margin: EdgeInsets.only(left: ResponsiveHelper.getWidth(8)),
                              padding: EdgeInsets.all(ResponsiveHelper.getWidth(2)),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor,
                                borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(10)),
                              ),
                              constraints: BoxConstraints(
                                minWidth: ResponsiveHelper.getWidth(18),
                                minHeight: ResponsiveHelper.getHeight(18),
                              ),
                              child: Center(
                                child: Text(
                                  filterCount.toString(),
                                  style: TextStyle(
                                    fontSize: ResponsiveHelper.getFontSize(10),
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        }),
                      ],
                    ),
                  ),
                ),

                // Active filters chips
                Obx(() {
                  final filters = <Widget>[];

                  if (widget.controller.selectedRating.value > 0) {
                    filters.add(_buildFilterChip(
                      '${widget.controller.selectedRating.value}+ ⭐',
                          () => widget.controller.updateRating(0),
                    ));
                  }

                  if (widget.controller.minPrice.value > 0 || widget.controller.maxPrice.value < 50) {
                    filters.add(_buildFilterChip(
                      '\$${widget.controller.minPrice.value.toInt()}-\$${widget.controller.maxPrice.value.toInt()}',
                          () => widget.controller.updatePriceRange(const RangeValues(0, 50)),
                    ));
                  }

                  for (var dietary in widget.controller.selectedDietary) {
                    filters.add(_buildFilterChip(
                      dietary,
                          () => widget.controller.toggleDietary(dietary),
                    ));
                  }

                  if (widget.controller.isDeliveryFree.value) {
                    filters.add(_buildFilterChip(
                      'Free delivery',
                          () => widget.controller.isDeliveryFree.value = false,
                    ));
                  }

                  if (widget.controller.isOpenNow.value) {
                    filters.add(_buildFilterChip(
                      'Open now',
                          () => widget.controller.isOpenNow.value = false,
                    ));
                  }

                  return Wrap(
                    spacing: ResponsiveHelper.getWidth(8),
                    runSpacing: ResponsiveHelper.getHeight(8),
                    children: filters,
                  );
                }),
              ],
            ),
          ),

          // Filter Panel (expandable)
          Obx(() => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: widget.controller.showFilters.value ? ResponsiveHelper.getHeight(350) : 0,
            child: widget.controller.showFilters.value
                ? SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.getWidth(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),

                  // Header with Reset
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filters',
                        style: TextStyle(
                          fontSize: ResponsiveHelper.getFontSize(18),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () => widget.controller.resetFilters(),
                        child: const Text('Reset All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Price Range
                  const Text('Price Range', style: TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Obx(() => RangeSlider(
                    values: widget.controller.selectedPriceRange.value ?? const RangeValues(0, 50),
                    min: 0,
                    max: 50,
                    divisions: 50,
                    labels: RangeLabels(
                      '\$${widget.controller.selectedPriceRange.value?.start.toInt()}',
                      '\$${widget.controller.selectedPriceRange.value?.end.toInt()}',
                    ),
                    onChanged: (values) => widget.controller.updatePriceRange(values),
                  )),
                  const SizedBox(height: 16),

                  // Rating Filter
                  const Text('Minimum Rating', style: TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildRatingChip(0, 'All'),
                      _buildRatingChip(4, '4+ ★'),
                      _buildRatingChip(5, '4.5+ ★'),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Dietary Preferences
                  const Text('Dietary Preferences', style: TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: widget.controller.dietaryOptions.map((option) {
                      final isSelected = widget.controller.selectedDietary.contains(option['value']);
                      return FilterChip(
                        label: Text(option['label']),
                        selected: isSelected,
                        onSelected: (_) => widget.controller.toggleDietary(option['value']),
                        avatar: Icon(option['icon'], size: 18),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Other Filters
                  Row(
                    children: [
                      Expanded(
                        child: FilterChip(
                          label: const Text('Free Delivery'),
                          selected: widget.controller.isDeliveryFree.value,
                          onSelected: (value) => widget.controller.isDeliveryFree.value = value,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilterChip(
                          label: const Text('Open Now'),
                          selected: widget.controller.isOpenNow.value,
                          onSelected: (value) => widget.controller.isOpenNow.value = value,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Sort By
                  const Text('Sort By', style: TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: widget.controller.sortOptions.map((option) {
                      final isSelected = widget.controller.selectedSortBy.value == option['value'];
                      return ChoiceChip(
                        label: Text(option['label']),
                        selected: isSelected,
                        onSelected: (_) => widget.controller.updateSortBy(option['value']),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Apply Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => widget.controller.applyFilters(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                      ),
                      child: const Text('Apply Filters'),
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                ],
              ),
            )
                : const SizedBox.shrink(),
          )),

          const Divider(),

          // Search Results or Recent Searches
          Expanded(
            child: Obx(() {
              if (widget.controller.searchQuery.value.isNotEmpty && widget.controller.searchResults.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Iconsax.search_normal, size: ResponsiveHelper.getWidth(64), color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No results found for "${widget.controller.searchQuery.value}"',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              if (widget.controller.searchQuery.value.isNotEmpty) {
                return ListView.builder(
                  itemCount: widget.controller.searchResults.length,
                  itemBuilder: (context, index) {
                    final item = widget.controller.searchResults[index];
                    if (item['searchType'] == 'restaurant') {
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            item['image'],
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 50,
                                height: 50,
                                color: Colors.grey[200],
                                child: const Icon(Iconsax.shop),
                              );
                            },
                          ),
                        ),
                        title: Text(item['name']),
                        subtitle: Text(item['cuisine']),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Iconsax.star, size: 16, color: Colors.amber),
                            Text(' ${item['rating']}'),
                          ],
                        ),
                        onTap: () {
                          Get.back();
                          widget.controller.onSearchItemTap(item);
                        },
                      );
                    } else {
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            item['image'],
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 50,
                                height: 50,
                                color: Colors.grey[200],
                                child: const Icon(Iconsax.cup),
                              );
                            },
                          ),
                        ),
                        title: Text(item['name']),
                        subtitle: Text('\$${item['price']} • ${item['restaurant']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Iconsax.star, size: 16, color: Colors.amber),
                            Text(' ${item['rating']}'),
                          ],
                        ),
                        onTap: () {
                          Get.back();
                          widget.controller.onSearchItemTap(item);
                        },
                      );
                    }
                  },
                );
              }

              // Recent Searches
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Searches',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.getFontSize(16),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () => widget.controller.clearRecentSearches(),
                          child: const Text('Clear All'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: widget.controller.recentSearches.length,
                      itemBuilder: (context, index) {
                        final search = widget.controller.recentSearches[index];
                        return ListTile(
                          leading: Icon(Iconsax.clock, size: ResponsiveHelper.getWidth(20)),
                          title: Text(search),
                          trailing: Icon(Iconsax.arrow_right_3, size: ResponsiveHelper.getWidth(16)),
                          onTap: () {
                            _searchController.text = search;
                            widget.controller.performSearch(search);
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, VoidCallback onDelete) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveHelper.getWidth(8),
        vertical: ResponsiveHelper.getHeight(6),
      ),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: ResponsiveHelper.getFontSize(12),
              color: Colors.orange,
            ),
          ),
          SizedBox(width: ResponsiveHelper.getWidth(4)),
          GestureDetector(
            onTap: onDelete,
            child: Icon(Iconsax.close_square, size: ResponsiveHelper.getWidth(14), color: Colors.orange),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingChip(int rating, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: widget.controller.selectedRating.value == rating,
        onSelected: (_) => widget.controller.updateRating(rating),
        avatar: rating > 0 ? const Icon(Iconsax.star, size: 16, color: Colors.amber) : null,
      ),
    );
  }
}