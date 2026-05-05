import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/core/services/api_service.dart';
import 'package:jyb_app/core/routes/app_routes.dart';
import 'package:jyb_app/data/models/api_mappers.dart';
import 'package:jyb_app/data/models/user_model.dart';
import 'package:jyb_app/core/utils/responsive_helper.dart';

import '../../core/theme/app_theme.dart';

class ProfileController extends GetxController {
  // User data
  var user = UserModel.getMockUser().obs;

  // Loading states
  var isLoading = false.obs;
  var isEditing = false.obs;

  // Edit form controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  // Selected index for menu
  var selectedMenuIndex = 0.obs;

  // Menu items
  final List<Map<String, dynamic>> menuItems = [
    {'icon': Iconsax.profile_circle, 'title': 'Personal Information', 'route': 'info'},
    {'icon': Iconsax.location, 'title': 'My Addresses', 'route': 'addresses'},
    {'icon': Iconsax.card, 'title': 'Payment Methods', 'route': 'payments'},
    {'icon': Iconsax.heart, 'title': 'Favorites', 'route': 'favorites'},
    {'icon': Iconsax.notification, 'title': 'Notifications', 'route': 'notifications'},
    {'icon': Iconsax.security_safe, 'title': 'Privacy & Security', 'route': 'privacy'},
    {'icon': Iconsax.message_question, 'title': 'Help & Support', 'route': 'help'},
    {'icon': Iconsax.document_text, 'title': 'Terms & Conditions', 'route': 'terms'},
    {'icon': Iconsax.logout, 'title': 'Logout', 'route': 'logout'},
  ];

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  Future<void> loadUserData() async {
    isLoading.value = true;
    try {
      final res = await ApiService.get('/auth/me');
      if (res.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(res.body);
        final data = body['data'] ?? body;
        if (data != null && data is Map<String, dynamic>) {
          final addresses = await _loadAddresses();
          user.value = ApiMappers.user(data, addresses: addresses);
          nameController.text = user.value.name;
          emailController.text = user.value.email;
          phoneController.text = user.value.phone;
          isLoading.value = false;
          return;
        }
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }

    user.value = UserModel(
      id: '',
      name: 'User',
      email: '',
      phone: '',
      addresses: const [],
      savedCards: const [],
      preferences: const {},
    );
    isLoading.value = false;
  }

  Future<List<AddressModel>> _loadAddresses() async {
    try {
      final response = await ApiService.get('/customer/addresses');
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final data = body is Map ? body['data'] : body;
        if (data is List) return data.map(ApiMappers.address).toList();
      }
    } catch (e) {
      debugPrint('Error loading addresses: $e');
    }
    return const [];
  }

  Future<void> addAddress({
    required String label,
    required String street,
    required String city,
    String postalCode = '',
    bool isDefault = false,
  }) async {
    try {
      final response = await ApiService.post('/customer/addresses', {
        'label': label,
        'street': street,
        'city': city,
        'postalCode': postalCode,
        'isDefault': isDefault,
      });
      if (response.statusCode == 200) {
        await loadUserData();
        Get.back();
      }
    } catch (e) {
      Get.snackbar('Address Error', 'Unable to add address: $e');
    }
  }

  Future<void> setDefaultAddress(AddressModel address) async {
    try {
      final response = await ApiService.patch('/customer/addresses/${address.id}/default', null);
      if (response.statusCode == 200) await loadUserData();
    } catch (e) {
      Get.snackbar('Address Error', 'Unable to update address: $e');
    }
  }

  Future<void> deleteAddress(AddressModel address) async {
    try {
      final response = await ApiService.delete('/customer/addresses/${address.id}');
      if (response.statusCode == 200) await loadUserData();
    } catch (e) {
      Get.snackbar('Address Error', 'Unable to delete address: $e');
    }
  }

  void toggleEditMode() {
    if (isEditing.value) {
      // Save changes
      saveProfile();
    } else {
      // Enter edit mode
      nameController.text = user.value.name;
      emailController.text = user.value.email;
      phoneController.text = user.value.phone;
      isEditing.value = true;
    }
  }

  void saveProfile() {
    // Validate name
    if (nameController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Name cannot be empty',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    // Validate email
    if (emailController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Email cannot be empty',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    if (!emailController.text.contains('@') || !emailController.text.contains('.')) {
      Get.snackbar(
        'Error',
        'Please enter a valid email address',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    // Validate phone
    if (phoneController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Phone number cannot be empty',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    isLoading.value = true;

    final currentUser = user.value;
    user.value = UserModel(
      id: currentUser.id,
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      avatarUrl: currentUser.avatarUrl,
      addresses: currentUser.addresses,
      savedCards: currentUser.savedCards,
      preferences: currentUser.preferences,
    );
    isEditing.value = false;
    isLoading.value = false;

    Get.snackbar(
      'Saved Locally',
      'The API does not expose profile updates yet.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
      duration: const Duration(seconds: 2),
    );
  }

  void cancelEdit() {
    isEditing.value = false;
    nameController.clear();
    emailController.clear();
    phoneController.clear();
  }

  void selectMenuItem(int index) {
    selectedMenuIndex.value = index;
    final route = menuItems[index]['route'];

    switch (route) {
      case 'info':
        _showPersonalInfoBottomSheet();
        break;
      case 'addresses':
        _showAddressesBottomSheet();
        break;
      case 'payments':
        _showPaymentMethodsBottomSheet();
        break;
      case 'favorites':
        Get.snackbar(
          'Favorites',
          'Your favorite restaurants will appear here',
          snackPosition: SnackPosition.TOP,
          margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        );
        break;
      case 'notifications':
        _showNotificationsBottomSheet();
        break;
      case 'privacy':
        Get.snackbar(
          'Privacy & Security',
          'Privacy settings coming soon',
          snackPosition: SnackPosition.TOP,
          margin: EdgeInsets.all(ResponsiveHelper.getWidth(16)),
        );
        break;
      case 'help':
        _showHelpBottomSheet();
        break;
      case 'terms':
        _showTermsBottomSheet();
        break;
      case 'logout':
        _logout();
        break;
    }
  }

  void _showPersonalInfoBottomSheet() {
    nameController.text = user.value.name;
    emailController.text = user.value.email;
    phoneController.text = user.value.phone;

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(Get.context!).viewInsets.bottom + 24,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            const Text('Personal Information', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Iconsax.user))),
            const SizedBox(height: 16),
            TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Iconsax.sms))),
            const SizedBox(height: 16),
            TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone', prefixIcon: Icon(Iconsax.call))),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: Get.back, child: const Text('Cancel'))),
                const SizedBox(width: 16),
                Expanded(child: ElevatedButton(onPressed: () { saveProfile(); Get.back(); }, child: const Text('Save Changes'))),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showAddressesBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        constraints: BoxConstraints(maxHeight: Get.height * 0.7),
        child: Column(
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            const Row(children: [Icon(Iconsax.location, color: Colors.black), SizedBox(width: 12), Text('My Addresses', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))]),
            const SizedBox(height: 24),
            Expanded(
              child: Obx(() => ListView.builder(
                itemCount: user.value.addresses.length,
                itemBuilder: (context, index) {
                  final address = user.value.addresses[index];
                  return ListTile(
                    title: Text(address.label),
                    subtitle: Text(address.fullAddress),
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        if (!address.isDefault) const PopupMenuItem(value: 'default', child: Text('Set Default')),
                        const PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                      onSelected: (val) { if (val == 'default') setDefaultAddress(address); if (val == 'delete') deleteAddress(address); },
                    ),
                  );
                },
              )),
            ),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _showAddAddressBottomSheet, child: const Text('Add New Address'))),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showAddAddressBottomSheet() {
    final labelController = TextEditingController();
    final streetController = TextEditingController();
    final cityController = TextEditingController();
    final postalController = TextEditingController();
    var isDefault = false.obs;

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(Get.context!).viewInsets.bottom + 24,
        ),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Add New Address', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              TextField(controller: labelController, decoration: const InputDecoration(labelText: 'Label')),
              const SizedBox(height: 16),
              TextField(controller: streetController, decoration: const InputDecoration(labelText: 'Street')),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: TextField(controller: cityController, decoration: const InputDecoration(labelText: 'City'))),
                const SizedBox(width: 16),
                Expanded(child: TextField(controller: postalController, decoration: const InputDecoration(labelText: 'Postal Code'))),
              ]),
              const SizedBox(height: 16),
              Obx(() => SwitchListTile(value: isDefault.value, onChanged: (v) => isDefault.value = v, title: const Text('Set as Default'))),
              const SizedBox(height: 24),
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => addAddress(label: labelController.text, street: streetController.text, city: cityController.text, postalCode: postalController.text, isDefault: isDefault.value), child: const Text('Save Address'))),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showPaymentMethodsBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Payment Methods', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            if (user.value.savedCards.isEmpty) const Text('No saved cards')
            else ...user.value.savedCards.map((c) => ListTile(leading: const Icon(Iconsax.card), title: Text(c))),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Get.snackbar('Coming Soon', 'Card integration in progress'), child: const Text('Add New Card'))),
          ],
        ),
      ),
    );
  }

  void _showNotificationsBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Notifications', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Obx(() => SwitchListTile(title: const Text('Push Notifications'), value: user.value.preferences['notifications'] ?? false, onChanged: (v) { user.update((u) => u?.preferences['notifications'] = v); })),
            Obx(() => SwitchListTile(title: const Text('Email Updates'), value: user.value.preferences['emailUpdates'] ?? false, onChanged: (v) { user.update((u) => u?.preferences['emailUpdates'] = v); })),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: Get.back, child: const Text('Done'))),
          ],
        ),
      ),
    );
  }

  void _showHelpBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Help & Support', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(leading: const Icon(Iconsax.sms), title: const Text('support@jybfood.com')),
            ListTile(leading: const Icon(Iconsax.call), title: const Text('+1 234-567-8900')),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: Get.back, child: const Text('Close'))),
          ],
        ),
      ),
    );
  }

  void _showTermsBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        constraints: BoxConstraints(maxHeight: Get.height * 0.6),
        child: Column(
          children: [
            const Text('Terms & Conditions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const Expanded(child: SingleChildScrollView(child: Text('Demo terms...'))),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: Get.back, child: const Text('Close'))),
          ],
        ),
      ),
    );
  }

  void _logout() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Iconsax.logout, size: 60, color: Colors.red),
            const SizedBox(height: 16),
            const Text('Logout', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Are you sure you want to logout?'),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: Get.back, child: const Text('Cancel'))),
                const SizedBox(width: 16),
                Expanded(child: ElevatedButton(onPressed: () async { await ApiService.logout(); Get.offAllNamed(AppRoutes.login); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.red), child: const Text('Logout'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
