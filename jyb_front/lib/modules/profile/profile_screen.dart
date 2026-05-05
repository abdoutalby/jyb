// modules/profile/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/modules/profile/profile_controller.dart';
import 'package:jyb_app/core/theme/app_theme.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      init: ProfileController(),
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'My Profile',
              style: TextStyle(fontSize: ResponsiveHelper.getFontSize(20)),
            ),
            actions: [
              if (!controller.isEditing.value)
                TextButton(
                  onPressed: controller.toggleEditMode,
                  child: Text(
                    'Edit',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(14),
                      color: AppTheme.primaryColor,
                    ),
                  ),
                )
              else ...[
                TextButton(
                  onPressed: controller.cancelEdit,
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(14),
                      color: Colors.red,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: controller.toggleEditMode,
                  child: Text(
                    'Save',
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getFontSize(14),
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
          body: Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  _buildProfileHeader(controller),
                  SizedBox(height: ResponsiveHelper.getHeight(8)),
                  _buildStatsSection(controller),
                  SizedBox(height: ResponsiveHelper.getHeight(16)),
                  _buildMenuList(controller),
                  SizedBox(height: ResponsiveHelper.getHeight(80)),
                ],
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildProfileHeader(ProfileController controller) {
    return Container(
      margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(24)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.accentColor,
            AppTheme.primaryColor,
          ],
        ),
        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: ResponsiveHelper.getWidth(10),
            offset: Offset(0, ResponsiveHelper.getHeight(4)),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar
          Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: ResponsiveHelper.getWidth(10),
                      offset: Offset(0, ResponsiveHelper.getHeight(4)),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: ResponsiveHelper.getWidth(50),
                  backgroundColor: Colors.white,
                  backgroundImage: controller.user.value.avatarUrl != null
                      ? NetworkImage(controller.user.value.avatarUrl!)
                      : null,
                  child: controller.user.value.avatarUrl == null
                      ? Icon(Iconsax.profile_circle, size: ResponsiveHelper.getWidth(50), color: Colors.grey[400])
                      : null,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.all(ResponsiveHelper.getWidth(8)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: ResponsiveHelper.getWidth(4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Iconsax.camera,
                    size: ResponsiveHelper.getWidth(16),
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveHelper.getHeight(20)),

          // Name
          if (!controller.isEditing.value)
            Text(
              controller.user.value.name,
              style: TextStyle(
                fontSize: ResponsiveHelper.getFontSize(22),
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            )
          else
            TextField(
              controller: controller.nameController,
              style: const TextStyle(color: Colors.black),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'Full Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: ResponsiveHelper.getWidth(16),
                  vertical: ResponsiveHelper.getHeight(12),
                ),
              ),
            ),

          SizedBox(height: ResponsiveHelper.getHeight(8)),

          // Email
          if (!controller.isEditing.value)
            Text(
              controller.user.value.email,
              style: TextStyle(
                fontSize: ResponsiveHelper.getFontSize(14),
                color: Colors.grey[600],
              ),
            )
          else
            TextField(
              controller: controller.emailController,
              decoration: InputDecoration(
                hintText: 'Email',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: ResponsiveHelper.getWidth(16),
                  vertical: ResponsiveHelper.getHeight(12),
                ),
              ),
            ),

          SizedBox(height: ResponsiveHelper.getHeight(4)),

          // Phone
          if (!controller.isEditing.value)
            Text(
              controller.user.value.phone,
              style: TextStyle(
                fontSize: ResponsiveHelper.getFontSize(14),
                color: Colors.grey[600],
              ),
            )
          else
            TextField(
              controller: controller.phoneController,
              decoration: InputDecoration(
                hintText: 'Phone',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(8)),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: ResponsiveHelper.getWidth(16),
                  vertical: ResponsiveHelper.getHeight(12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(ProfileController controller) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: ResponsiveHelper.getWidth(16)),
      padding: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: ResponsiveHelper.getWidth(10),
            offset: Offset(0, ResponsiveHelper.getHeight(2)),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            Iconsax.bag_2,
            '12',
            'Total Orders',
          ),
          Container(
            width: ResponsiveHelper.getWidth(1),
            height: ResponsiveHelper.getHeight(40),
            color: Colors.grey[200],
          ),
          _buildStatItem(
            Iconsax.star,
            '24',
            'Reviews',
          ),
          Container(
            width: ResponsiveHelper.getWidth(1),
            height: ResponsiveHelper.getHeight(40),
            color: Colors.grey[200],
          ),
          _buildStatItem(
            Iconsax.heart,
            '8',
            'Favorites',
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: ResponsiveHelper.getWidth(24), color: AppTheme.primaryColor),
        SizedBox(height: ResponsiveHelper.getHeight(8)),
        Text(
          value,
          style: TextStyle(
            fontSize: ResponsiveHelper.getFontSize(18),
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: ResponsiveHelper.getHeight(4)),
        Text(
          label,
          style: TextStyle(
            fontSize: ResponsiveHelper.getFontSize(11),
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuList(ProfileController controller) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.getWidth(16)),
      itemCount: controller.menuItems.length,
      itemBuilder: (context, index) {
        final item = controller.menuItems[index];
        return Container(
          margin: EdgeInsets.only(bottom: ResponsiveHelper.getHeight(8)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(ResponsiveHelper.getWidth(12)),
          ),
          child: ListTile(
            leading: Icon(
              item['icon'],
              color: item['title'] == 'Logout' ? Colors.red : AppTheme.primaryColor,
              size: ResponsiveHelper.getWidth(24),
            ),
            title: Text(
              item['title'],
              style: TextStyle(
                fontSize: ResponsiveHelper.getFontSize(16),
                fontWeight: FontWeight.w500,
                color: item['title'] == 'Logout' ? Colors.red : AppTheme.textPrimary,
              ),
            ),
            trailing: Icon(
              Iconsax.arrow_right_3,
              size: ResponsiveHelper.getWidth(20),
              color: Colors.grey[400],
            ),
            onTap: () => controller.selectMenuItem(index),
          ),
        );
      },
    );
  }
}