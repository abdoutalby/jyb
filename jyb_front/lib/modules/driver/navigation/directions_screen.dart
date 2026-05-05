// modules/driver/directions_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';
import 'package:url_launcher/url_launcher.dart';

class DirectionsScreen extends StatelessWidget {
  final String destinationAddress;
  final String? destinationName;
  final String restaurantAddress;
  final String? restaurantName;

  const DirectionsScreen({
    super.key,
    required this.destinationAddress,
    this.destinationName,
    required this.restaurantAddress,
    this.restaurantName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Directions',
          style: TextStyle(fontSize: ResponsiveHelper.getFontSize(18)),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        child: Column(
          children: [
            // Pickup Location Card
            _buildLocationCard(
              icon: Iconsax.shop,
              title: 'Pickup Location',
              name: restaurantName ?? 'Restaurant',
              address: restaurantAddress,
              color: AppTheme.primaryColor,
            ),

            SizedBox(height: ResponsiveHelper.getHeight(16)),

            // Delivery Location Card
            _buildLocationCard(
              icon: Iconsax.location,
              title: 'Delivery Location',
              name: destinationName ?? 'Customer',
              address: destinationAddress,
              color: Colors.red,
            ),

            SizedBox(height: ResponsiveHelper.getHeight(24)),

            // Navigation Options
            Container(
              padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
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
                  Text(
                    'Get Directions',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(18),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),

                  _buildDirectionButton(
                    icon: Iconsax.map,
                    label: 'Google Maps',
                    description: 'Open in Google Maps app',
                    color: Colors.blue,
                    onPressed: () => _openMaps('google'),
                  ),

                  SizedBox(height: ResponsiveHelper.getHeight(12)),

                  _buildDirectionButton(
                    icon: Iconsax.mobile,
                    label: 'Apple Maps',
                    description: 'Open in Apple Maps app',
                    color: Colors.black,
                    onPressed: () => _openMaps('apple'),
                  ),

                  SizedBox(height: ResponsiveHelper.getHeight(12)),

                  _buildDirectionButton(
                    icon: Iconsax.location,
                    label: 'Waze',
                    description: 'Open in Waze app',
                    color: Colors.blue.shade900,
                    onPressed: () => _openMaps('waze'),
                  ),
                ],
              ),
            ),

            SizedBox(height: ResponsiveHelper.getHeight(16)),

            // Driving Tips
            Container(
              padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
              ),
              child: Row(
                children: [
                  Icon(Iconsax.lamp, color: Colors.blue.shade700, size: ResponsiveHelper.getWidth(24)),
                  SizedBox(width: ResponsiveHelper.getWidth(12)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pro Tip',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.getFontSize(14),
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        Text(
                          'Share your live location with the customer for a smoother delivery experience.',
                          style: TextStyle(
                            fontSize: ResponsiveHelper.getFontSize(12),
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard({
    required IconData icon,
    required String title,
    required String name,
    required String address,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: ResponsiveHelper.getWidth(50),
            height: ResponsiveHelper.getWidth(50),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
            ),
            child: Icon(icon, color: color, size: ResponsiveHelper.getWidth(24)),
          ),
          SizedBox(width: ResponsiveHelper.getWidth(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getFontSize(12),
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: ResponsiveHelper.getHeight(4)),
                Text(
                  name,
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getFontSize(16),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: ResponsiveHelper.getHeight(4)),
                Text(
                  address,
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getFontSize(12),
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectionButton({
    required IconData icon,
    required String label,
    required String description,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
        child: Container(
          padding: EdgeInsets.all(ResponsiveHelper.getWidth(12)),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[200]!),
            borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
          ),
          child: Row(
            children: [
              Container(
                width: ResponsiveHelper.getWidth(50),
                height: ResponsiveHelper.getWidth(50),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
                ),
                child: Icon(icon, color: color, size: ResponsiveHelper.getWidth(24)),
              ),
              SizedBox(width: ResponsiveHelper.getWidth(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: ResponsiveHelper.getFontSize(16),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: ResponsiveHelper.getFontSize(12),
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Iconsax.arrow_right_3, size: ResponsiveHelper.getWidth(16), color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openMaps(String mapType) async {
    String url;

    if (mapType == 'google') {
      url = 'https://www.google.com/maps/dir/?api=1&destination=${Uri.encodeComponent(destinationAddress)}';
    } else if (mapType == 'apple') {
      url = 'https://maps.apple.com/?daddr=${Uri.encodeComponent(destinationAddress)}&dirflg=d';
    } else {
      url = 'https://waze.com/ul?q=${Uri.encodeComponent(destinationAddress)}&navigate=yes';
    }

    final Uri uri = Uri.parse(url);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showErrorDialog('Could not open $mapType Maps');
      }
    } catch (e) {
      _showErrorDialog('Error opening maps');
    }
  }

  void _showErrorDialog(String message) {
    Get.dialog(
      AlertDialog(
        title: Text('Navigation Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }
}