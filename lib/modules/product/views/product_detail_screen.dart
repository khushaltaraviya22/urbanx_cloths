import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/providers/product_controller.dart';
import '../../../data/providers/cart_controller.dart';
import '../../../data/providers/wishlist_controller.dart';

class ProductDetailScreen extends GetView<ProductController> {
  const ProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final id = Get.arguments as String;
    controller.resetSelection();
    controller.loadProduct(id);
    controller.trackView(id);
    final cart = Get.find<CartController>();
    final wl = Get.find<WishlistController>();

    return Obx(
      () {
        if (controller.isLoading.value) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        final p = controller.product.value;
        if (p == null) {
          return const Scaffold(
            body: Center(
              child: Text('Product not found'),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.offWhite,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: MediaQuery.of(context).size.height * 0.5,
                pinned: true,
                backgroundColor: AppColors.lightGrey,
                leading: GestureDetector(
                  onTap: () => Get.back(),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_back_ios_new, size: 18),
                  ),
                ),
                actions: [
                  GestureDetector(
                    onTap: () => wl.toggle(p.id),
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle),
                      child: Obx(() {
                        final f = wl.isWishlisted(p.id);
                        return Icon(f ? Icons.favorite : Icons.favorite_border,
                            size: 20,
                            color:
                                f ? AppColors.saleBadge : AppColors.darkGrey);
                      }),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(children: [
                    // Hero with Material wrapper for smooth animation
                    Hero(
                      tag: 'product_${p.id}',
                      child: Material(
                        type: MaterialType.transparency,
                        child: PageView.builder(
                          itemCount: p.images.length,
                          onPageChanged: controller.setImageIndex,
                          itemBuilder: (_, i) => AppCachedImage(
                              imageUrl: p.images[i],
                              width: double.infinity,
                              height: double.infinity),
                        ),
                      ),
                    ),
                    if (p.images.length > 1)
                      Positioned(
                        bottom: 16,
                        left: 0,
                        right: 0,
                        child: Obx(() => Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                  p.images.length,
                                  (i) => AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        width: controller
                                                    .selectedImageIndex.value ==
                                                i
                                            ? 24
                                            : 8,
                                        height: 8,
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 3),
                                        decoration: BoxDecoration(
                                          color: controller.selectedImageIndex
                                                      .value ==
                                                  i
                                              ? AppColors.primary
                                              : AppColors.mediumGrey,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                      )),
                            )),
                      ),
                  ]),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.brand.toUpperCase(),
                          style: AppTypography.sectionHeader
                              .copyWith(color: AppColors.accent),
                        ),
                        const SizedBox(height: 6),
                        Text(p.name, style: AppTypography.h2),
                        const SizedBox(height: 12),
                        PriceDisplay(
                          price: p.price,
                          salePrice: p.salePrice,
                          discount: p.discount,
                          large: true,
                          isDetailsScreen: true,
                        ),
                        const SizedBox(height: 12),
                        if (p.totalReviews > 0)
                          Row(children: [
                            RatingBarIndicator(
                              rating: p.averageRating,
                              itemCount: 5,
                              itemSize: 18,
                              unratedColor: AppColors.lightGrey,
                              itemBuilder: (_, __) => const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFFFB800),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                                '${p.averageRating} (${p.totalReviews} reviews)',
                                style: AppTypography.bodySmall
                                    .copyWith(fontWeight: FontWeight.w500)),
                          ]),
                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 16),

                        // Colors
                        if (p.colors.isNotEmpty) ...[
                          Obx(() => Text(
                              'COLOR: ${p.colors[controller.selectedColorIndex.value].name}',
                              style: AppTypography.labelLarge)),
                          const SizedBox(height: 12),
                          Obx(() => Row(
                                  children: List.generate(p.colors.length, (i) {
                                final c = p.colors[i];
                                final s =
                                    controller.selectedColorIndex.value == i;
                                return GestureDetector(
                                  onTap: () => controller.selectColor(i),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 36,
                                    height: 36,
                                    margin: const EdgeInsets.only(right: 10),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(int.parse(
                                          c.hex.replaceFirst('#', '0xFF'))),
                                      border: Border.all(
                                          color: s
                                              ? AppColors.primary
                                              : AppColors.lightGrey,
                                          width: s ? 2.5 : 1.5),
                                    ),
                                  ),
                                );
                              }))),
                          const SizedBox(height: 24),
                        ],

                        // Sizes
                        Text('SELECT SIZE', style: AppTypography.labelLarge),
                        const SizedBox(height: 12),
                        Obx(() => Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: p.sizes.map((sz) {
                                final s =
                                    controller.selectedSize.value == sz.size;
                                final a = sz.stock > 0;
                                return GestureDetector(
                                  onTap: a
                                      ? () => controller.selectSize(sz.size)
                                      : null,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 56,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: s
                                          ? AppColors.primary
                                          : AppColors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: s
                                              ? AppColors.primary
                                              : AppColors.lightGrey,
                                          width: s ? 2 : 1),
                                    ),
                                    child: Center(
                                        child: Text(sz.size,
                                            style: AppTypography.labelLarge
                                                .copyWith(
                                              color: s
                                                  ? AppColors.white
                                                  : a
                                                      ? AppColors.primary
                                                      : AppColors.mediumGrey,
                                              decoration: a
                                                  ? null
                                                  : TextDecoration.lineThrough,
                                            ))),
                                  ),
                                );
                              }).toList(),
                            )),

                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 16),
                        Text('DESCRIPTION', style: AppTypography.labelLarge),
                        const SizedBox(height: 8),
                        Text(p.description, style: AppTypography.bodyMedium),
                        if (p.material.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Row(children: [
                            const Icon(Icons.layers_outlined,
                                size: 18, color: AppColors.darkGrey),
                            const SizedBox(width: 10),
                            Flexible(
                                child: Text('Material: ${p.material}',
                                    style: AppTypography.bodySmall)),
                          ]),
                        ],
                        const SizedBox(height: 100),
                      ]),
                ),
              ),
            ],
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                )
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                        border: Border.all(color: AppColors.lightGrey),
                        borderRadius: BorderRadius.circular(12)),
                    child: Obx(() => Row(children: [
                          IconButton(
                              icon: const Icon(Icons.remove, size: 18),
                              onPressed: controller.quantity.value > 1
                                  ? () => controller.setQuantity(
                                      controller.quantity.value - 1)
                                  : null),
                          Text('${controller.quantity.value}',
                              style: AppTypography.labelLarge),
                          IconButton(
                              icon: const Icon(Icons.add, size: 18),
                              onPressed: () => controller
                                  .setQuantity(controller.quantity.value + 1)),
                        ])),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Obx(
                      () => ElevatedButton.icon(
                        onPressed: cart.isLoading.value
                            ? null
                            : () {
                                if (controller.selectedSize.value == null) {
                                  Get.snackbar(
                                      'Size Required', 'Please select a size',
                                      snackPosition: SnackPosition.BOTTOM);
                                  return;
                                }
                                cart.addToCart(
                                  product: p,
                                  size: controller.selectedSize.value!,
                                  color: p.colors.isNotEmpty
                                      ? p
                                          .colors[controller
                                              .selectedColorIndex.value]
                                          .name
                                      : '',
                                  quantity: controller.quantity.value,
                                );
                              },
                        icon: cart.isLoading.value
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: AppColors.white))
                            : const Icon(Icons.shopping_bag_outlined, size: 20),
                        label: Text(
                            cart.isLoading.value ? 'ADDING...' : 'ADD TO BAG',
                            style: AppTypography.button
                                .copyWith(color: AppColors.white)),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
