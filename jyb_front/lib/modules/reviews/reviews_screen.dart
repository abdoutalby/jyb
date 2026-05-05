// modules/reviews/reviews_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import 'package:jyb_app/modules/reviews/reviews_controller.dart';
import 'package:jyb_app/data/models/review_model.dart';

class ReviewsScreen extends StatelessWidget {
  final dynamic restaurantId;
  final dynamic driverId;
  final String title;

  const ReviewsScreen({
    super.key,
    this.restaurantId,
    this.driverId,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>?;
    final displayTitle = title == 'Reviews' ? (args?['title'] ?? 'Reviews') : title;
    final rId = restaurantId ?? args?['restaurantId'];
    final dId = driverId ?? args?['driverId'];

    // We use Get.put with a tag to support multiple instances if needed, 
    // but also fallback to the one from binding if available.
    final controller = Get.put(
      ReviewsController(restaurantId: rId, driverId: dId),
      tag: (rId ?? dId ?? 'my').toString(),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Reviews - $displayTitle',
          style: TextStyle(fontSize: ResponsiveHelper.getFontSize(18)),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.reviews.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Iconsax.star, size: 64, color: Colors.grey[300]),
                SizedBox(height: 16),
                Text(
                  'No reviews yet',
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
              ],
            ),
          );
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _buildRatingSummary(controller),
            ),
            SliverPadding(
              padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return _buildReviewCard(controller.reviews[index]);
                  },
                  childCount: controller.reviews.length,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildRatingSummary(ReviewsController controller) {
    return Container(
      margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(20)),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                controller.averageRating.value.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: ResponsiveHelper.getFontSize(48),
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < controller.averageRating.value.floor()
                        ? Iconsax.star1
                        : Iconsax.star,
                    size: 16,
                    color: Colors.amber,
                  );
                }),
              ),
              SizedBox(height: 4),
              Text(
                '${controller.reviews.length} Reviews',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
          SizedBox(width: 32),
          Expanded(
            child: Column(
              children: List.generate(5, (index) {
                int starCount = 5 - index;
                int count = controller.reviews.where((r) => r.rating.floor() == starCount).length;
                double percent = controller.reviews.isEmpty ? 0 : count / controller.reviews.length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    children: [
                      Text('$starCount', style: TextStyle(fontSize: 12)),
                      SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: percent,
                            backgroundColor: Colors.grey[200],
                            color: Colors.amber,
                            minHeight: 4,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(ReviewModel review) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                child: Text(
                  review.userName.take(1).toUpperCase(),
                  style: TextStyle(color: AppTheme.primaryColor),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${review.createdAt.day}/${review.createdAt.month}/${review.createdAt.year}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < review.rating ? Iconsax.star1 : Iconsax.star,
                    size: 14,
                    color: index < review.rating ? Colors.amber : Colors.grey[300],
                  );
                }),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            review.comment,
            style: TextStyle(color: Colors.grey[800], height: 1.4),
          ),
        ],
      ),
    );
  }
}

extension _Take on String {
  String take(int count) => length <= count ? this : substring(0, count);
}
