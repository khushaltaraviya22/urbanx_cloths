import 'package:get/get.dart';
import '../models/models.dart';
import '../repositories/cart_repository.dart';
import 'auth_controller.dart';

class OrderController extends GetxController {
  final _repo = Get.find<OrderRepository>();
  final _auth = Get.find<AuthController>();
  final orders = <OrderModel>[].obs;
  final Rx<OrderModel?> currentOrder = Rx<OrderModel?>(null);
  final isLoading = true.obs;
  final isPlacingOrder = false.obs;

  Future<void> loadUserOrders() async {
    if (_auth.uid == null) return;
    try {
      isLoading.value = true;
      orders.value = await _repo.getUserOrders(_auth.uid!);
    } catch (e) {
      Get.snackbar('Error', '$e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadOrder(String id) async {
    try {
      isLoading.value = true;
      currentOrder.value = await _repo.getOrder(id);
    } finally {
      isLoading.value = false;
    }
  }

  void streamOrder(String id) {
    currentOrder.bindStream(_repo.streamOrder(id));
  }

  Future<String?> placeOrder({
    required List<CartItemModel> items,
    required Map<String, dynamic> address,
    required String paymentMethod,
  }) async {
    if (_auth.uid == null) return null;
    try {
      isPlacingOrder.value = true;
      final sub = items.fold(0.0, (s, i) => s + i.subtotal);
      final ship = sub > 999 ? 0.0 : 99.0;
      final t = sub * 0.18;
      final order = OrderModel(
        id: '', userId: _auth.uid!,
        items: items.map((i) => OrderItem(
          productId: i.productId, productName: i.productName, thumbnailUrl: i.thumbnailUrl,
          size: i.size, color: i.color, quantity: i.quantity, price: i.effectivePrice, subtotal: i.subtotal,
        )).toList(),
        subtotal: sub, discount: 0, shippingCharge: ship, tax: t, totalAmount: sub + ship + t,
        shippingAddress: address, paymentMethod: paymentMethod, paymentStatus: 'pending',
        orderStatus: 'placed',
        statusHistory: [StatusHistory(status: 'placed', timestamp: DateTime.now(), note: 'Order placed successfully')],
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      );
      return await _repo.placeOrder(order);
    } catch (e) {
      Get.snackbar('Error', '$e', snackPosition: SnackPosition.BOTTOM);
      return null;
    } finally {
      isPlacingOrder.value = false;
    }
  }
}
