// modules/auth/auth_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jyb_app/widgets/jyb_global_app_widgets.dart';
import 'package:jyb_app/core/routes/app_routes.dart';
import 'package:jyb_app/core/services/api_service.dart';

class AuthController extends GetxController {
  // Loading state
  var isLoading = false.obs;

  // Remember me state
  var rememberMe = false.obs;

  // Password visibility
  var isPasswordVisible = false.obs;
  var isConfirmPasswordVisible = false.obs;

  // Text controllers (kept for backward compatibility)
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  Null get restaurantImageFile => null;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  // Toggle password visibility
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  // Toggle remember me
  void toggleRememberMe(bool value) {
    rememberMe.value = value;
  }

  // Login method
  Future<void> login() async {
    if (emailController.text.trim().isEmpty) {
      JybDialog.showError(message: 'Please enter your email');
      return;
    }
    if (passwordController.text.isEmpty) {
      JybDialog.showError(message: 'Please enter your password');
      return;
    }

    isLoading.value = true;

    try {
      final response = await ApiService.post('/auth/login', {
        'email': emailController.text.trim(),
        'password': passwordController.text,
      }, useToken: false);

      isLoading.value = false;

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        if (body['success'] == true) {
          final data = body['data'];
          if (data is Map<String, dynamic>) {
            await ApiService.saveAuthSession(data);
          }
          final String roleStr = data != null ? (data['role'] ?? 'CUSTOMER') : 'CUSTOMER';

          switch (roleStr) {
            case 'DELIVERY_DRIVER':
              Get.offAllNamed(AppRoutes.driver);
              break;
            case 'RESTAURANT_OWNER':
              Get.offAllNamed(AppRoutes.owner);
              break;
            case 'ADMIN':
            case 'SUPER_ADMIN':
              Get.offAllNamed(AppRoutes.owner);
              break;
            default:
              Get.offAllNamed(AppRoutes.home);
          }
        } else {
          JybDialog.showError(
            message: body['message'] ?? 'Authentication failed',
          );
        }
      } else {
        _showErrorFromResponse(response);
      }
    } catch (e) {
      isLoading.value = false;
      JybDialog.showError(message: 'Network error: $e');
    }
  }

  // Original register method (unchanged, kept for backward compatibility)
  Future<void> register([String? selectedRole]) async {
    if (nameController.text.trim().isEmpty) {
      JybDialog.showError(message: 'Please enter your name');
      return;
    }
    if (emailController.text.trim().isEmpty) {
      JybDialog.showError(message: 'Please enter your email');
      return;
    }
    if (phoneController.text.trim().isEmpty) {
      JybDialog.showError(message: 'Please enter your phone number');
      return;
    }
    if (passwordController.text.isEmpty) {
      JybDialog.showError(message: 'Please enter your password');
      return;
    }
    if (passwordController.text.length < 8) {
      JybDialog.showError(message: 'Password must be at least 8 characters');
      return;
    }
    if (confirmPasswordController.text != passwordController.text) {
      JybDialog.showError(message: 'Passwords do not match');
      return;
    }

    isLoading.value = true;

    final role = selectedRole ?? 'CUSTOMER';
    String endpoint = '/auth/register-customer';
    if (role == 'DELIVERY_DRIVER') {
      endpoint = '/auth/register-driver';
    } else if (role == 'RESTAURANT_OWNER') {
      endpoint = '/auth/register-restaurant-owner';
    }

    try {
      final response = await ApiService.post(endpoint, {
        'fullName': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phoneNumber': phoneController.text.trim(),
        'password': passwordController.text,
      }, useToken: false);

      isLoading.value = false;

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        if (body['success'] == true) {
          final data = body['data'];
          if (data is Map<String, dynamic>) {
            await ApiService.saveAuthSession(data);
          }
          final String roleStr = data != null ? (data['role'] ?? 'CUSTOMER') : 'CUSTOMER';

          JybDialog.showSuccess(
            title: 'Registration Successful',
            message:
                body['message'] ??
                'Your account has been created successfully!',
            onConfirm: () {
              if (roleStr == 'DELIVERY_DRIVER') {
                Get.offAllNamed(AppRoutes.driver);
              } else if (roleStr == 'RESTAURANT_OWNER') {
                Get.offAllNamed(AppRoutes.owner);
              } else {
                Get.offAllNamed(AppRoutes.home);
              }
            },
          );
          return;
        } else {
          JybDialog.showError(
            message: body['message'] ?? 'Registration failed',
          );
        }
      } else {
        _showErrorFromResponse(response);
      }
    } catch (e) {
      isLoading.value = false;
      JybDialog.showError(message: 'Network error: $e');
    }
  }

  // NEW: Registration method for two‑step UI – displays real backend errors
  // modules/auth/auth_controller.dart (only registerWithData method changed)
  // ... everything else stays exactly the same ...

  Future<void> registerWithData(Map<String, dynamic> userData) async {
    final String name = userData['name']?.trim() ?? '';
    final String email = userData['email']?.trim() ?? '';
    final String phone = userData['phone']?.trim() ?? '';
    final String password = userData['password'] ?? '';
    final String role = userData['role'] ?? 'CUSTOMER';

    if (name.isEmpty) {
      JybDialog.showError(message: 'Please enter your name');
      return;
    }
    if (email.isEmpty) {
      JybDialog.showError(message: 'Please enter your email');
      return;
    }
    if (phone.isEmpty) {
      JybDialog.showError(message: 'Please enter your phone number');
      return;
    }
    if (password.isEmpty) {
      JybDialog.showError(message: 'Please enter your password');
      return;
    }
    if (password.length < 8) {
      JybDialog.showError(message: 'Password must be at least 8 characters');
      return;
    }

    final isDriver = (role == 'DRIVER' || role == 'DELIVERY_DRIVER');
    final String endpoint = isDriver
        ? '/auth/register-driver'
        : '/auth/register-customer';

    isLoading.value = true;

    try {
      final Map<String, dynamic> requestBody = {
        'fullName': name,
        'email': email,
        'phoneNumber': phone,
        'password': password,
      };

      if (isDriver) {
        requestBody['vehicleType'] = userData['vehicleType'] ?? 'BIKE';
        requestBody['licenseNumber'] = userData['driverLicense'] ?? '';
        requestBody['zone'] = userData['zone'] ?? '';
      }

      final response = await ApiService.post(
        endpoint,
        requestBody,
        useToken: false,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        if (body['success'] == true) {
          final data = body['data'];
          if (data is Map<String, dynamic>) {
            await ApiService.saveAuthSession(data);
          }
          final String roleStr = data != null ? (data['role'] ?? 'CUSTOMER') : 'CUSTOMER';

          JybDialog.showSuccess(
            title: 'Registration Successful',
            message:
                body['message'] ??
                'Your account has been created successfully!',
            onConfirm: () {
              switch (roleStr) {
                case 'DELIVERY_DRIVER':
                  Get.offAllNamed(AppRoutes.driver);
                  break;
                case 'RESTAURANT_OWNER':
                  Get.offAllNamed(AppRoutes.owner);
                  break;
                case 'ADMIN':
                case 'SUPER_ADMIN':
                  Get.offAllNamed(AppRoutes.owner);
                  break;
                default:
                  Get.offAllNamed(AppRoutes.home);
              }
            },
          );
        } else {
          JybDialog.showError(
            message: body['message'] ?? 'Registration failed',
          );
        }
      } else {
        _showErrorFromResponse(response);
      }
    } catch (e) {
      JybDialog.showError(message: 'Network error: $e');
    } finally {
      isLoading.value = false; // ✅ loading is always turned off
    }
  }

  // Helper to extract error message from any unsuccessful HTTP response
  void _showErrorFromResponse(dynamic response) {
    String errorMsg = 'Failed to connect to server';
    try {
      final Map<String, dynamic> body = json.decode(response.body);
      errorMsg = body['message'] ?? body['error'] ?? 'Request failed';
    } catch (_) {
      // If response body is not JSON, use status code
      errorMsg = 'Server error (${response.statusCode})';
    }
    JybDialog.showError(message: errorMsg);
  }

  // Forgot password method
  Future<void> resetPassword() async {
    if (emailController.text.trim().isEmpty) {
      JybDialog.showError(message: 'Please enter your email');
      return;
    }
    isLoading.value = true;
    await Future.delayed(const Duration(seconds: 2));
    isLoading.value = false;
    JybDialog.showSuccess(
      title: 'Reset Link Sent',
      message: 'We have sent a password reset link to ${emailController.text}',
      onConfirm: () => Get.offAllNamed(AppRoutes.login),
    );
  }

  // Navigation
  void goToRegister() => Get.toNamed(AppRoutes.register);
  void goToLogin() => Get.back();
  void goToForgotPassword() => Get.toNamed(AppRoutes.forgotPassword);
}
