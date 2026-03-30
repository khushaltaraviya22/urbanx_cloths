import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app_routes.dart';
import '../modules/splash/splash_screen.dart';
import '../modules/onboarding/onboarding_screen.dart';
import '../modules/auth/views/login_screen.dart';
import '../modules/auth/views/signup_screen.dart';
import '../modules/home/views/main_screen.dart';
import '../modules/product/views/product_detail_screen.dart';
import '../modules/product/views/product_list_screen.dart';
import '../modules/checkout/views/checkout_screen.dart';
import '../modules/orders/views/orders_screen.dart';
import '../modules/orders/views/order_detail_screen.dart';
import '../modules/search/views/search_screen.dart';
import '../modules/notifications/views/notifications_screen.dart';
import '../modules/profile/views/edit_profile_screen.dart';
import '../admin/views/admin_dashboard.dart';
import '../admin/views/admin_add_product_screen.dart';
import '../admin/views/admin_edit_product_screen.dart';
import '../admin/views/admin_manage_products_screen.dart';
import '../admin/views/admin_manage_orders_screen.dart';
import '../admin/views/admin_manage_users_screen.dart';
import '../bindings/initial_binding.dart';
import '../data/providers/auth_controller.dart';

// Admin route guard
class AdminMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();
    if (!auth.isAdmin) {
      return const RouteSettings(name: AppRoutes.main);
    }
    return null;
  }
}

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => const SignupScreen(),
      binding: AuthBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainScreen(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.productDetail,
      page: () => const ProductDetailScreen(),
      binding: ProductBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.categoryProducts,
      page: () => const ProductListScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.search,
      page: () => const SearchScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.checkout,
      page: () => const CheckoutScreen(),
      binding: CartBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: AppRoutes.orders,
      page: () => const OrdersScreen(),
      binding: OrderBinding(),
    ),
    GetPage(
      name: AppRoutes.orderDetail,
      page: () => const OrderDetailScreen(),
      binding: OrderBinding(),
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsScreen(),
    ),
    GetPage(
      name: AppRoutes.editProfile,
      page: () => const EditProfileScreen(),
    ),
    // Admin — guarded
    GetPage(
      name: AppRoutes.adminDashboard,
      page: () => const AdminDashboard(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: AppRoutes.adminAddProduct,
      page: () => const AdminAddProductScreen(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: AppRoutes.adminEditProduct,
      page: () => const AdminEditProductScreen(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: AppRoutes.adminManageProducts,
      page: () => const AdminManageProductsScreen(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: AppRoutes.adminOrders,
      page: () => const AdminManageOrdersScreen(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: AppRoutes.adminUsers,
      page: () => const AdminManageUsersScreen(),
      middlewares: [AdminMiddleware()],
    ),
  ];
}
