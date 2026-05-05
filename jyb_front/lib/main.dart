// main.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jyb_app/core/routes/app_routes.dart';
import 'package:jyb_app/core/theme/app_theme.dart';

import 'package:get_storage/get_storage.dart';

import 'package:jyb_app/core/bindings/initial_binding.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'JYB',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      defaultTransition: Transition.fadeIn,
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.routes,
    );
  }
}
