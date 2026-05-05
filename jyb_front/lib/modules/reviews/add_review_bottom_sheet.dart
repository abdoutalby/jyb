// modules/reviews/add_review_bottom_sheet.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import 'package:jyb_app/modules/reviews/reviews_controller.dart';

class AddReviewBottomSheet extends StatefulWidget {
  final dynamic restaurantId;
  final dynamic driverId;
  final dynamic orderId;
  final String title;

  const AddReviewBottomSheet({
    super.key,
    this.restaurantId,
    this.driverId,
    this.orderId,
    required this.title,
  });

  @override
  State<AddReviewBottomSheet> createState() => _AddReviewBottomSheetState();
}

class _AddReviewBottomSheetState extends State<AddReviewBottomSheet> {
  double _rating = 5.0;
  final _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(ResponsiveHelper.getWidth(24)),
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(ResponsiveHelper.getWidth(24)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: ResponsiveHelper.getWidth(40),
                height: ResponsiveHelper.getHeight(4),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: ResponsiveHelper.getHeight(24)),
              Text(
                'Rate your experience',
                style: TextStyle(
                  fontSize: ResponsiveHelper.getFontSize(20),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: ResponsiveHelper.getHeight(8)),
              Text(
                widget.driverId != null
                    ? '${widget.title} & Delivery'
                    : widget.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: ResponsiveHelper.getFontSize(14),
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: ResponsiveHelper.getHeight(32)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () => setState(() => _rating = index + 1.0),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.getWidth(4)),
                      child: Icon(
                        index < _rating ? Iconsax.star1 : Iconsax.star,
                        size: ResponsiveHelper.getWidth(40),
                        color: index < _rating ? Colors.amber : Colors.grey[300],
                      ),
                    ),
                  );
                }),
              ),
              SizedBox(height: ResponsiveHelper.getHeight(32)),
              TextField(
                controller: _commentController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Share your thoughts about the food or service...',
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: ResponsiveHelper.getHeight(32)),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitReview,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getHeight(16)),
                  ),
                  child: _isSubmitting
                      ? SizedBox(
                          height: ResponsiveHelper.getHeight(20),
                          width: ResponsiveHelper.getHeight(20),
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Submit Review',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.getFontSize(16),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              SizedBox(height: ResponsiveHelper.getHeight(16)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitReview() async {
    if (_commentController.text.trim().isEmpty) {
      Get.snackbar('Empty Comment', 'Please write a comment before submitting.');
      return;
    }

    setState(() => _isSubmitting = true);

    final controller = Get.put(ReviewsController(
      restaurantId: widget.restaurantId,
      driverId: widget.driverId,
    ));

    final success = await controller.postReview(
      rating: _rating,
      comment: _commentController.text.trim(),
      orderId: widget.orderId,
    );

    if (success) {
      Get.back();
      Get.snackbar(
        'Review Submitted',
        'Thank you for your feedback!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      setState(() => _isSubmitting = false);
      Get.snackbar('Error', 'Failed to submit review. Please try again.');
    }
  }
}
