import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/providers/order_controller.dart';
import '../../../routes/app_routes.dart';

class OrdersScreen extends GetView<OrderController> {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    controller.loadUserOrders();
    final statusColors = {
      'placed': AppColors.info, 'confirmed': AppColors.info,
      'shipped': AppColors.warning, 'delivered': AppColors.success,
      'cancelled': AppColors.error, 'returned': AppColors.error,
    };

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(title: const Text('My Orders'), leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 20), onPressed: () => Get.back())),
      body: Obx(() {
        if (controller.isLoading.value) return const Center(child: CircularProgressIndicator());
        if (controller.orders.isEmpty) return const EmptyState(icon: Icons.receipt_long_outlined, title: 'No orders yet', subtitle: 'Your order history will appear here');

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.orders.length,
          itemBuilder: (_, i) {
            final o = controller.orders[i];
            final sc = statusColors[o.orderStatus] ?? AppColors.darkGrey;

            return GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.orderDetail, arguments: o.id),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('#${o.id.length > 15 ? o.id.substring(0, 15) : o.id}', style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w600)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: sc.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                      child: Text(o.orderStatus.toUpperCase(), style: AppTypography.labelSmall.copyWith(color: sc, fontWeight: FontWeight.w700)),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  ...o.items.take(2).map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(children: [
                      ClipRRect(borderRadius: BorderRadius.circular(8), child: AppCachedImage(imageUrl: item.thumbnailUrl, width: 44, height: 52)),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(item.productName, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text('Size ${item.size} × ${item.quantity}', style: AppTypography.labelSmall),
                      ])),
                    ]),
                  )),
                  if (o.items.length > 2) Text('+${o.items.length - 2} more items', style: AppTypography.labelSmall),
                  const Divider(),
                  const SizedBox(height: 4),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(DateFormat('dd MMM yyyy').format(o.createdAt), style: AppTypography.bodySmall),
                    Text('₹${o.totalAmount.toStringAsFixed(0)}', style: AppTypography.labelLarge.copyWith(fontSize: 16)),
                  ]),
                ]),
              ),
            );
          },
        );
      }),
    );
  }
}
