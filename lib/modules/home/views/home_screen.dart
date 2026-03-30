import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/providers/auth_controller.dart';
import '../../../data/providers/home_controller.dart';
import '../../../data/models/models.dart';
import '../../../routes/app_routes.dart';
import '../widgets/product_card.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        return RefreshIndicator(
          onRefresh: controller.refreshAll,
          color: AppColors.primary,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                floating: true, snap: true,
                backgroundColor: AppColors.offWhite,
                toolbarHeight: 70, centerTitle: false,
                title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('URBANX', style: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: 2)),
                  Obx(() => Text(
                    auth.user.value != null ? 'Hello, ${auth.user.value!.displayName.split(' ').first}' : 'Discover Fashion',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.darkGrey),
                  )),
                ]),
                actions: [
                  IconButton(onPressed: () => Get.toNamed(AppRoutes.search), icon: const Icon(Icons.search)),
                  IconButton(onPressed: () => Get.toNamed(AppRoutes.notifications), icon: const Icon(Icons.notifications_none_outlined)),
                  const SizedBox(width: 8),
                ],
              ),

              // Banner
              SliverToBoxAdapter(
                child: Container(
                  height: 200,
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: AppColors.primaryGradient,
                    boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: Stack(children: [
                    Positioned(right: -30, top: -30, child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.accent.withValues(alpha: 0.1)))),
                    Positioned(right: 20, bottom: 20, child: Container(width: 80, height: 80, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.accent.withValues(alpha: 0.08)))),
                    Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('SUMMER\nCOLLECTION', style: GoogleFonts.playfairDisplay(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.white, height: 1.1)),
                        const SizedBox(height: 8),
                        Text('Up to 50% off on selected items', style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.accentLight)),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(8)),
                          child: Text('SHOP NOW', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 1)),
                        ),
                      ]),
                    ),
                  ]),
                ),
              ),

              // Category chips
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: SizedBox(
                    height: 90,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        _Chip(Icons.man_outlined, 'Men', () => Get.toNamed(AppRoutes.categoryProducts, arguments: 'men')),
                        _Chip(Icons.woman_outlined, 'Women', () => Get.toNamed(AppRoutes.categoryProducts, arguments: 'women')),
                        _Chip(Icons.child_care_outlined, 'Kids', () => Get.toNamed(AppRoutes.categoryProducts, arguments: 'kids')),
                        _Chip(Icons.local_fire_department_outlined, 'Sale', () {}, color: AppColors.saleBadge),
                        _Chip(Icons.new_releases_outlined, 'New In', () {}, color: AppColors.accent),
                      ],
                    ),
                  ),
                ),
              ),

              _section('Flash Sale', 'Limited time', controller.flashSale, showSale: true),
              _section('Trending Now', "What's hot", controller.trending),
              _section('New Arrivals', 'Just dropped', controller.newArrivals),
              _section('Best Sellers', 'Most loved', controller.bestSellers),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        );
      }),
    );
  }

  SliverToBoxAdapter _section(String title, String sub, RxList<ProductModel> products, {bool showSale = false}) {
    return SliverToBoxAdapter(
      child: Obx(() => Column(children: [
        const SizedBox(height: 8),
        SectionHeader(title: title, subtitle: sub, onViewAll: () {}),
        const SizedBox(height: 8),
        SizedBox(
          height: 280,
          child: products.isEmpty
              ? Center(child: Text('No products', style: AppTypography.bodySmall))
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: products.length,
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ProductCard(product: products[i], showSale: showSale),
                  ),
                ),
        ),
      ])),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _Chip(this.icon, this.label, this.onTap, {this.color});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 70, margin: const EdgeInsets.only(right: 12),
      child: Column(children: [
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            color: (color ?? AppColors.primary).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: (color ?? AppColors.primary).withValues(alpha: 0.15)),
          ),
          child: Icon(icon, color: color ?? AppColors.primary, size: 26),
        ),
        const SizedBox(height: 8),
        Text(label, style: AppTypography.labelMedium.copyWith(color: AppColors.charcoal, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
      ]),
    ),
  );
}
