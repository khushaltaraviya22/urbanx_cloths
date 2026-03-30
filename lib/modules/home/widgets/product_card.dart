import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/models/models.dart';
import '../../../data/providers/wishlist_controller.dart';
import '../../../routes/app_routes.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final bool showSale;

  const ProductCard({super.key, required this.product, this.showSale = false});

  @override
  Widget build(BuildContext context) {
    final wl = Get.find<WishlistController>();

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.productDetail, arguments: product.id),
      child: Container(
        padding: const EdgeInsetsGeometry.only(bottom: 10,top: 0),
        margin: const EdgeInsets.symmetric(vertical: 4),
        width: ((MediaQuery.of(context).size.width - 30) - 12) / 2,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: AppColors.white,
          border: Border.all(color: Colors.black12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'product_${product.id}',
                  child: Material(
                    type: MaterialType.transparency,
                    child: Container(
                      height: 160,
                      width: double.infinity,
                      clipBehavior: Clip.antiAlias,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(15),
                          topRight: Radius.circular(15),
                        ),
                      ),
                      child: product.images.isNotEmpty
                          ? AppCachedImage(
                              imageUrl: product.thumbnailUrl.isNotEmpty ? product.thumbnailUrl : product.images.first,
                              width: double.infinity, fit: BoxFit.cover, height: 160,
                            )
                          : const Center(child: Icon(Icons.image_outlined, size: 40, color: AppColors.mediumGrey)),
                    ),
                  ),
                ),
                Positioned(
                  top: 8, right: 8,
                  child: GestureDetector(
                    onTap: () => wl.toggle(product.id),
                    child: Obx(() {
                      final f = wl.isWishlisted(product.id);
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8)],
                        ),
                        child: Icon(f ? Icons.favorite : Icons.favorite_border, size: 16, color: f ? AppColors.saleBadge : AppColors.darkGrey),
                      );
                    }),
                  ),
                ),
                if (showSale && product.isOnSale)
                  Positioned(top: 8, left: 8, child: SaleBadge(discount: product.discount)),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.brand.toUpperCase(),
                    style: AppTypography.sectionHeader.copyWith(fontSize: 9, letterSpacing: 1.5, color: AppColors.mediumGrey),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(product.name, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500, height: 1.3), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  PriceDisplay(price: product.price, salePrice: product.salePrice, discount: product.discount),
                  if (product.totalReviews > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(children: [
                        const Icon(Icons.star_rounded, size: 14, color: Color(0xFFFFB800)),
                        const SizedBox(width: 3),
                        Text('${product.averageRating}', style: AppTypography.labelSmall.copyWith(fontWeight: FontWeight.w600, color: AppColors.charcoal)),
                        Text(' (${product.totalReviews})', style: AppTypography.labelSmall),
                      ]),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
