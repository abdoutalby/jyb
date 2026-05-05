import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jyb_app/core/routes/app_routes.dart';
import 'package:jyb_app/core/services/api_service.dart';

class RoleMiddleware extends GetMiddleware {
  final List<String> allowedRoles;

  RoleMiddleware({required this.allowedRoles});

  @override
  RouteSettings? redirect(String? route) {
    final token = ApiService.token;
    final role = ApiService.role;

    // If not logged in, go to login
    if (token == null || token.isEmpty) {
      return const RouteSettings(name: AppRoutes.login);
    }

    // If role is allowed, proceed
    if (allowedRoles.contains(role)) {
      return null;
    }

    // Otherwise, redirect to the correct dashboard based on role
    if (role == 'DELIVERY_DRIVER') {
      return const RouteSettings(name: AppRoutes.driver);
    } else if (role == 'RESTAURANT_OWNER') {
      return const RouteSettings(name: AppRoutes.owner);
    } else {
      return const RouteSettings(name: AppRoutes.home);
    }
  }
}
