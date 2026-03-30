import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../data/providers/cart_controller.dart';
import 'home_screen.dart';
import '../../category/views/category_screen.dart';
import '../../wishlist/views/wishlist_screen.dart';
import '../../cart/views/cart_screen.dart';
import '../../profile/views/profile_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final idx = 0.obs;
    final screens = [
      const HomeScreen(),
      const CategoryScreen(),
      const WishlistScreen(),
      const CartScreen(),
      const ProfileScreen(),
    ];

    return Obx(() => Scaffold(
      body: IndexedStack(index: idx.value, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        child: SafeArea(
          child: BottomNavigationBar(
            currentIndex: idx.value,
            onTap: (i) => idx.value = i,
            selectedLabelStyle: AppTypography.labelSmall.copyWith(fontWeight: FontWeight.w700, fontSize: 11),
            unselectedLabelStyle: AppTypography.labelSmall.copyWith(fontSize: 11),
            items: [
              const BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
              const BottomNavigationBarItem(icon: Icon(Icons.grid_view_outlined), activeIcon: Icon(Icons.grid_view), label: 'Category'),
              const BottomNavigationBarItem(icon: Icon(Icons.favorite_outline), activeIcon: Icon(Icons.favorite), label: 'Wishlist'),
              BottomNavigationBarItem(
                icon: Obx(() {
                  final c = Get.find<CartController>().cartCount;
                  return Badge(
                    isLabelVisible: c > 0,
                    label: Text('$c', style: const TextStyle(fontSize: 10, color: AppColors.white)),
                    child: const Icon(Icons.shopping_bag_outlined),
                  );
                }),
                activeIcon: const Icon(Icons.shopping_bag),
                label: 'Bag',
              ),
              const BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        ),
      ),
    ));
  }
}
