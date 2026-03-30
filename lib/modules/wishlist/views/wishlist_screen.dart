import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/providers/wishlist_controller.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/models/models.dart';
import '../../../routes/app_routes.dart';

class WishlistScreen extends GetView<WishlistController> {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(title: const Text('Wishlist')),
      body: Obx(() {
        if (controller.wishlistIds.isEmpty) {
          return const EmptyState(
            icon: Icons.favorite_outline,
            title: 'Your wishlist is empty',
            subtitle: 'Save items you love for later',
          );
        }

        // Use a key based on wishlistIds to force rebuild
        return FutureBuilder<List<ProductModel>>(
          key: ValueKey(controller.wishlistIds.toList().toString()),
          future: Get.find<ProductRepository>().getByIds(controller.wishlistIds),
          builder: (_, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: AppColors.primary));

            final products = snap.data!;
            if (products.isEmpty) {
              return const EmptyState(icon: Icons.favorite_outline, title: 'Your wishlist is empty');
            }

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, childAspectRatio: 0.65, crossAxisSpacing: 12, mainAxisSpacing: 12,
              ),
              itemCount: products.length,
              itemBuilder: (_, i) {
                final p = products[i];
                return GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.productDetail, arguments: p.id),
                  child: Container(
                    decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                        flex: 3,
                        child: Stack(children: [
                          AppCachedImage(
                            imageUrl: p.thumbnailUrl.isNotEmpty ? p.thumbnailUrl : (p.images.isNotEmpty ? p.images.first : ''),
                            width: double.infinity, height: double.infinity, borderRadius: 16,
                          ),
                          Positioned(
                            top: 8, right: 8,
                            child: GestureDetector(
                              onTap: () => controller.toggle(p.id),
                              child: Container(
                                width: 32, height: 32,
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4)],
                                ),
                                child: const Icon(Icons.favorite, size: 16, color: AppColors.saleBadge),
                              ),
                            ),
                          ),
                        ]),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.brand.toUpperCase(), style: AppTypography.sectionHeader.copyWith(fontSize: 9, color: AppColors.mediumGrey)),
                          const SizedBox(height: 2),
                          Text(p.name, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          PriceDisplay(price: p.price, salePrice: p.salePrice),
                        ]),
                      ),
                    ]),
                  ),
                );
              },
            );
          },
        );
      }),
    );
  }
}
