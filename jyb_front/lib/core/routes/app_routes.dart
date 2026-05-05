// core/routes/app_routes.dart (add home route)
import 'package:get/get.dart';
import 'package:jyb_app/core/routes/role_middleware.dart';
import 'package:jyb_app/modules/splash/splash_binding.dart';
import 'package:jyb_app/modules/splash/splash_screen.dart';
import 'package:jyb_app/modules/auth/login_screen.dart';
import 'package:jyb_app/modules/auth/register_screen.dart';
import 'package:jyb_app/modules/auth/forgot_password_screen.dart';
import 'package:jyb_app/modules/auth/auth_binding.dart';
import 'package:jyb_app/modules/home/home_screen.dart';
import 'package:jyb_app/modules/home/home_binding.dart';
import 'package:jyb_app/modules/cart/cart_binding.dart';
import 'package:jyb_app/modules/cart/cart_screen.dart';
import 'package:jyb_app/modules/driver/driver_binding.dart';
import 'package:jyb_app/modules/driver/driver_screen.dart';
import 'package:jyb_app/modules/orders/orders_binding.dart';
import 'package:jyb_app/modules/orders/orders_screen.dart';
import 'package:jyb_app/modules/owner/owner_binding.dart';
import 'package:jyb_app/modules/owner/owner_screen.dart';
import 'package:jyb_app/modules/profile/profile_binding.dart';
import 'package:jyb_app/modules/profile/profile_screen.dart';
import 'package:jyb_app/modules/restaurant/browse_restaurants_screen.dart';
import 'package:jyb_app/modules/restaurant/restaurant_binding.dart';
import 'package:jyb_app/modules/restaurant/restaurant_screen.dart';
import 'package:jyb_app/modules/reviews/reviews_binding.dart';
import 'package:jyb_app/modules/reviews/reviews_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String cart = '/cart';
  static const String orders = '/orders';
  static const String profile = '/profile';
  static const String owner = '/owner';
  static const String driver = '/driver';
  static const String browseRestaurants = '/browse-restaurants';
  static const String restaurant = '/restaurant';
  static const String reviews = '/reviews';

  static final List<GetPage> routes = [
    GetPage(
      name: splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: login,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: register,
      page: () => const RegisterScreen(),
      binding: AuthBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: forgotPassword,
      page: () => const ForgotPasswordScreen(),
      binding: AuthBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: home,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
      middlewares: [
        RoleMiddleware(allowedRoles: ['CUSTOMER', 'ADMIN', 'SUPER_ADMIN']),
      ],
    ),
    GetPage(
      name: cart,
      page: () => const CartScreen(),
      binding: CartBinding(),
      transition: Transition.rightToLeft,
      middlewares: [
        RoleMiddleware(allowedRoles: ['CUSTOMER']),
      ],
    ),
    GetPage(
      name: orders,
      page: () => const OrdersScreen(),
      binding: OrdersBinding(),
      transition: Transition.rightToLeft,
      middlewares: [
        RoleMiddleware(allowedRoles: ['CUSTOMER']),
      ],
    ),
    GetPage(
      name: profile,
      page: () => const ProfileScreen(),
      binding: ProfileBinding(),
      transition: Transition.rightToLeft,
      middlewares: [
        RoleMiddleware(
          allowedRoles: [
            'CUSTOMER',
            'DELIVERY_DRIVER',
            'RESTAURANT_OWNER',
            'ADMIN',
            'SUPER_ADMIN',
          ],
        ),
      ],
    ),
    GetPage(
      name: owner,
      page: () => const OwnerScreen(),
      binding: OwnerBinding(),
      transition: Transition.rightToLeft,
      middlewares: [
        RoleMiddleware(
          allowedRoles: ['RESTAURANT_OWNER', 'ADMIN', 'SUPER_ADMIN'],
        ),
      ],
    ),
    GetPage(
      name: driver,
      page: () => const DriverScreen(),
      binding: DriverBinding(),
      transition: Transition.rightToLeft,
      middlewares: [
        RoleMiddleware(
          allowedRoles: ['DELIVERY_DRIVER', 'ADMIN', 'SUPER_ADMIN'],
        ),
      ],
    ),
    GetPage(
      name: browseRestaurants,
      page: () => const BrowseRestaurantsScreen(),
      transition: Transition.rightToLeft,
      middlewares: [
        RoleMiddleware(allowedRoles: ['CUSTOMER', 'ADMIN', 'SUPER_ADMIN']),
      ],
    ),
    GetPage(
      name: restaurant,
      page: () => const RestaurantScreen(),
      binding: RestaurantBinding(),
      transition: Transition.rightToLeft,
      middlewares: [
        RoleMiddleware(allowedRoles: ['CUSTOMER', 'ADMIN', 'SUPER_ADMIN']),
      ],
    ),
    GetPage(
      name: reviews,
      page: () => const ReviewsScreen(title: 'Reviews'),
      binding: ReviewsBinding(),
      transition: Transition.rightToLeft,
      middlewares: [
        RoleMiddleware(allowedRoles: ['CUSTOMER', 'ADMIN', 'SUPER_ADMIN']),
      ],
    ),
  ];
}
