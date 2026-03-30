import 'package:get/get.dart';
import '../models/models.dart';
import '../repositories/cart_repository.dart';
import 'auth_controller.dart';

class CartController extends GetxController {
  final _repo = Get.find<CartRepository>();
  final _auth = Get.find<AuthController>();
  final cartItems = <CartItemModel>[].obs;
  final isLoading = false.obs;

  int get cartCount => cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      cartItems.fold(0.0, (sum, item) => sum + item.subtotal);

  double get shipping => subtotal > 999 ? 0 : 99;

  double get tax => subtotal * 0.18;

  double get total => subtotal + shipping + tax;

  @override
  void onInit() {
    super.onInit();
    ever(_auth.firebaseUser, (_) => _bind());
    _bind();
  }

  void _bind() {
    if (_auth.uid != null) {
      cartItems.bindStream(_repo.streamCart(_auth.uid!));
    } else {
      cartItems.clear();
    }
  }

  Future<void> addToCart(
      {required ProductModel product,
      required String size,
      String color = '',
      int quantity = 1}) async {
    if (_auth.uid == null) {
      Get.snackbar('Error', 'Please login first',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    try {
      isLoading.value = true;
      final item = CartItemModel(
          productId: product.id,
          productName: product.name,
          thumbnailUrl: product.thumbnailUrl.isNotEmpty
              ? product.thumbnailUrl
              : (product.images.isNotEmpty ? product.images.first : ''),
          size: size,
          color: color,
          quantity: quantity,
          price: product.price,
          salePrice: product.salePrice,
          addedAt: DateTime.now());
      await _repo.addToCart(_auth.uid!, item);
      Get.snackbar('Added to Bag', '${product.name} added',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2));
    } catch (e) {
      Get.snackbar('Error', '$e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateQuantity(CartItemModel item, int q) async {
    if (_auth.uid == null) return;
    await _repo.updateQty(
        _auth.uid!, '${item.productId}_${item.size}_${item.color}', q);
  }

  Future<void> removeItem(CartItemModel item) async {
    if (_auth.uid == null) return;
    await _repo.remove(
        _auth.uid!, '${item.productId}_${item.size}_${item.color}');
  }

  Future<void> clearCart() async {
    if (_auth.uid != null) await _repo.clearCart(_auth.uid!);
  }
}
