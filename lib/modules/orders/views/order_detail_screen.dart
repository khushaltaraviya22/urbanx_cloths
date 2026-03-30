import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/providers/order_controller.dart';

class OrderDetailScreen extends GetView<OrderController> {
  const OrderDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderId = Get.arguments as String;
    controller.streamOrder(orderId);

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: Text('Order #${orderId.length > 12 ? orderId.substring(0, 12) : orderId}'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 20), onPressed: () => Get.back()),
      ),
      body: Obx(() {
        final o = controller.currentOrder.value;
        if (o == null) return const Center(child: CircularProgressIndicator());

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            // Status timeline
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Order Status', style: AppTypography.h4),
                const SizedBox(height: 16),
                ...o.statusHistory.asMap().entries.map((e) {
                  final isLast = e.key == o.statusHistory.length - 1;
                  final s = e.value;
                  return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Column(children: [
                      Container(width: 24, height: 24, decoration: BoxDecoration(shape: BoxShape.circle, color: isLast ? AppColors.primary : AppColors.success),
                        child: Icon(isLast ? Icons.radio_button_checked : Icons.check, size: 14, color: AppColors.white)),
                      if (!isLast) Container(width: 2, height: 40, color: AppColors.lightGrey),
                    ]),
                    const SizedBox(width: 14),
                    Expanded(child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.status.toUpperCase(), style: AppTypography.labelLarge.copyWith(color: isLast ? AppColors.primary : AppColors.darkGrey)),
                        if (s.note != null) Text(s.note!, style: AppTypography.bodySmall),
                        Text(DateFormat('dd MMM yyyy, HH:mm').format(s.timestamp), style: AppTypography.labelSmall),
                      ]),
                    )),
                  ]);
                }),
              ]),
            ),

            const SizedBox(height: 16),

            // Items
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Items (${o.totalItems})', style: AppTypography.h4),
                const SizedBox(height: 12),
                ...o.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [
                    ClipRRect(borderRadius: BorderRadius.circular(10), child: AppCachedImage(imageUrl: item.thumbnailUrl, width: 60, height: 72)),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(item.productName, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500)),
                      Text('Size: ${item.size}  •  Qty: ${item.quantity}', style: AppTypography.bodySmall),
                    ])),
                    Text('₹${item.subtotal.toStringAsFixed(0)}', style: AppTypography.labelLarge),
                  ]),
                )),
                const Divider(height: 20),
                _Row('Subtotal', '₹${o.subtotal.toStringAsFixed(0)}'),
                if (o.discount > 0) _Row('Discount', '-₹${o.discount.toStringAsFixed(0)}'),
                _Row('Shipping', o.shippingCharge == 0 ? 'FREE' : '₹${o.shippingCharge.toStringAsFixed(0)}'),
                _Row('Tax', '₹${o.tax.toStringAsFixed(0)}'),
                const Divider(height: 16),
                _Row('Total', '₹${o.totalAmount.toStringAsFixed(0)}', bold: true),
              ]),
            ),

            const SizedBox(height: 16),

            // Shipping
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Shipping Address', style: AppTypography.h4),
                const SizedBox(height: 8),
                Text(
                  '${o.shippingAddress['street'] ?? ''}\n${o.shippingAddress['city'] ?? ''}, ${o.shippingAddress['state'] ?? ''}\n${o.shippingAddress['pincode'] ?? ''}',
                  style: AppTypography.bodyMedium,
                ),
              ]),
            ),

            if (o.trackingNumber != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  const Icon(Icons.local_shipping_outlined, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Tracking Number', style: AppTypography.labelMedium),
                    Text(o.trackingNumber!, style: AppTypography.labelLarge),
                  ]),
                ]),
              ),
            ],

            const SizedBox(height: 40),
          ]),
        );
      }),
    );
  }
}

class _Row extends StatelessWidget {
  final String l, v;
  final bool bold;
  const _Row(this.l, this.v, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(l, style: bold ? AppTypography.labelLarge : AppTypography.bodySmall),
        Text(v, style: bold ? AppTypography.h4 : AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
