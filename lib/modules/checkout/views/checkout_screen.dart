import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/providers/cart_controller.dart';
import '../../../data/providers/order_controller.dart';
import '../../../routes/app_routes.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    final orderCtrl = Get.put(OrderController());
    final formKey = GlobalKey<FormState>();
    final street = TextEditingController();
    final city = TextEditingController();
    final state = TextEditingController();
    final pin = TextEditingController();
    final payment = 'cod'.obs;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Checkout'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 20), onPressed: () => Get.back()),
      ),
      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // ━━━ Address ━━━
            Text('SHIPPING ADDRESS', style: AppTypography.sectionHeader),
            const SizedBox(height: 12),
            AppTextField(controller: street, label: 'Street Address', prefixIcon: Icons.home_outlined,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: AppTextField(controller: city, label: 'City', validator: (v) => v == null || v.isEmpty ? 'Required' : null)),
              const SizedBox(width: 12),
              Expanded(child: AppTextField(controller: state, label: 'State', validator: (v) => v == null || v.isEmpty ? 'Required' : null)),
            ]),
            const SizedBox(height: 12),
            AppTextField(controller: pin, label: 'Pincode', keyboardType: TextInputType.number,
              validator: (v) { if (v == null || v.isEmpty) return 'Required'; if (v.length != 6) return 'Enter 6-digit pincode'; return null; }),
            const SizedBox(height: 24),

            // ━━━ Payment ━━━
            Text('PAYMENT METHOD', style: AppTypography.sectionHeader),
            const SizedBox(height: 12),
            ...[
              ['cod', 'Cash on Delivery', 'Pay when you receive', Icons.money_outlined],
              ['upi', 'UPI Payment', 'Google Pay, PhonePe, etc.', Icons.account_balance_outlined],
              ['card', 'Credit / Debit Card', 'Visa, Mastercard, Rupay', Icons.credit_card_outlined],
            ].map((opt) => Obx(() => GestureDetector(
              onTap: () => payment.value = opt[0] as String,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: payment.value == opt[0] ? AppColors.primary.withOpacity(0.05) : AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: payment.value == opt[0] ? AppColors.primary : AppColors.lightGrey),
                ),
                child: Row(children: [
                  Icon(opt[3] as IconData, color: payment.value == opt[0] ? AppColors.primary : AppColors.darkGrey),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(opt[1] as String, style: AppTypography.labelLarge),
                    Text(opt[2] as String, style: AppTypography.bodySmall),
                  ])),
                  Radio<String>(value: opt[0] as String, groupValue: payment.value, onChanged: (v) => payment.value = v!),
                ]),
              ),
            ))),
            const SizedBox(height: 24),

            // ━━━ Summary ━━━
            Text('ORDER SUMMARY', style: AppTypography.sectionHeader),
            const SizedBox(height: 12),
            Obx(() => Column(children: [
              ...cart.cartItems.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Text('${item.productName} (${item.size} ×${item.quantity})', style: AppTypography.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  Text('₹${item.subtotal.toStringAsFixed(0)}', style: AppTypography.labelMedium),
                ]),
              )),
              const Divider(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Subtotal', style: AppTypography.bodyMedium),
                Text('₹${cart.subtotal.toStringAsFixed(0)}', style: AppTypography.labelLarge),
              ]),
              const SizedBox(height: 4),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Shipping', style: AppTypography.bodySmall),
                Text(cart.shipping == 0 ? 'FREE' : '₹${cart.shipping.toStringAsFixed(0)}', style: AppTypography.bodySmall),
              ]),
              const SizedBox(height: 4),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Tax (18%)', style: AppTypography.bodySmall),
                Text('₹${cart.tax.toStringAsFixed(0)}', style: AppTypography.bodySmall),
              ]),
              const Divider(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Total', style: AppTypography.h4),
                Text('₹${cart.total.toStringAsFixed(0)}', style: AppTypography.h3),
              ]),
            ])),
            const SizedBox(height: 32),

            // ━━━ Place Order ━━━
            Obx(() => AppButton(
              text: 'Place Order',
              isLoading: orderCtrl.isPlacingOrder.value,
              width: double.infinity,
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final orderId = await orderCtrl.placeOrder(
                  items: cart.cartItems,
                  address: {'street': street.text, 'city': city.text, 'state': state.text, 'pincode': pin.text},
                  paymentMethod: payment.value,
                );
                if (orderId != null) {
                  Get.defaultDialog(
                    title: 'Order Placed!',
                    titleStyle: AppTypography.h3,
                    middleText: 'Your order #${orderId.substring(0, 15)}... has been placed successfully.',
                    textConfirm: 'View Orders',
                    textCancel: 'Continue Shopping',
                    confirmTextColor: AppColors.white,
                    onConfirm: () { Get.back(); Get.offAllNamed(AppRoutes.main); Get.toNamed(AppRoutes.orders); },
                    onCancel: () => Get.offAllNamed(AppRoutes.main),
                  );
                }
              },
            )),
            const SizedBox(height: 40),
          ]),
        ),
      ),
    );
  }
}
