// core/utils/responsive_helper.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ResponsiveHelper {
  // Get screen width and height
  static double screenWidth = Get.width;
  static double screenHeight = Get.height;

  // Responsive padding, margin, and sizing
  static double getWidth(double value) => screenWidth * (value / 375); // 375 is base width (iPhone SE)
  static double getHeight(double value) => screenHeight * (value / 812); // 812 is base height (iPhone SE)
  static double getFontSize(double value) => getWidth(value);

  // Responsive spacing
  static double get horizontalPadding => getWidth(16);
  static double get verticalPadding => getHeight(16);

  // Responsive card sizes
  static double get foodCardWidth => getWidth(160);
  static double get foodCardHeight => getHeight(240);
  static double get popularCardWidth => getWidth(140);
  static double get popularCardHeight => getHeight(220);

  // Responsive image sizes
  static double get bannerHeight => getHeight(160);
  static double get categoryIconSize => getWidth(55);
  static double get restaurantImageSize => getWidth(80);

  // Responsive text sizes
  static double get titleSize => getFontSize(18);
  static double get subtitleSize => getFontSize(14);
  static double get bodySize => getFontSize(12);
  static double get smallSize => getFontSize(11);
}