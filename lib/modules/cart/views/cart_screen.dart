import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/providers/cart_controller.dart';
import '../../../routes/app_routes.dart';

class CartScreen extends GetView<CartController> {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(title: const Text('My Bag')),
      body: Obx(() {
        if (controller.cartItems.isEmpty) {
          return EmptyState(
            icon: Icons.shopping_bag_outlined,
            title: 'Your bag is empty',
            subtitle: 'Add items to your bag to get started',
            actionText: 'Start Shopping',
            onAction: () => Get.back(),
          );
        }

        return Column(children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.cartItems.length,
              itemBuilder: (_, i) {
                final item = controller.cartItems[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AppCachedImage(imageUrl: item.thumbnailUrl, width: 90, height: 110),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.productName, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 4),
                        Text('Size: ${item.size}  •  Color: ${item.color}', style: AppTypography.bodySmall),
                        const SizedBox(height: 8),
                        PriceDisplay(price: item.price, salePrice: item.salePrice),
                        const SizedBox(height: 8),
                        Row(children: [
                          _QtyBtn(Icons.remove, () => controller.updateQuantity(item, item.quantity - 1)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text('${item.quantity}', style: AppTypography.labelLarge),
                          ),
                          _QtyBtn(Icons.add, () => controller.updateQuantity(item, item.quantity + 1)),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                            onPressed: () => controller.removeItem(item),
                          ),
                        ]),
                      ],
                    )),
                  ]),
                );
              },
            ),
          ),

          // Bottom summary
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
            ),
            child: SafeArea(child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Subtotal', style: AppTypography.bodyMedium),
                Text('₹${controller.subtotal.toStringAsFixed(0)}', style: AppTypography.price),
              ]),
              const SizedBox(height: 4),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Delivery', style: AppTypography.bodySmall),
                Text(
                  controller.shipping == 0 ? 'FREE' : '₹99',
                  style: AppTypography.bodySmall.copyWith(
                    color: controller.shipping == 0 ? AppColors.success : null,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Total', style: AppTypography.h4),
                Text('₹${controller.total.toStringAsFixed(0)}', style: AppTypography.h3),
              ]),
              const SizedBox(height: 16),
              AppButton(
                text: 'Proceed to Checkout',
                onPressed: () => Get.toNamed(AppRoutes.checkout),
                width: double.infinity,
              ),
            ])),
          ),
        ]);
      }),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyBtn(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30, height: 30,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.lightGrey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: AppColors.primary),
      ),
    );
  }
}
