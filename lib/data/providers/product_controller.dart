import 'package:get/get.dart';
import '../models/models.dart';
import '../repositories/product_repository.dart';
import '../repositories/cart_repository.dart';
import '../repositories/auth_repository.dart';
import 'auth_controller.dart';

class ProductController extends GetxController {
  final _repo = Get.find<ProductRepository>();
  final Rx<ProductModel?> product = Rx<ProductModel?>(null);
  final reviews = <ReviewModel>[].obs;
  final isLoading = true.obs;
  final selectedSize = RxnString();
  final selectedColorIndex = 0.obs;
  final quantity = 1.obs;
  final selectedImageIndex = 0.obs;

  Future<void> loadProduct(String id) async {
    try {
      isLoading.value = true;
      product.value = await _repo.getProduct(id);
      final rr = Get.find<ReviewRepository>();
      reviews.value = await rr.getProductReviews(id);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load product', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  void selectSize(String s) => selectedSize.value = s;
  void selectColor(int i) => selectedColorIndex.value = i;
  void setQuantity(int q) { if (q >= 1) quantity.value = q; }
  void setImageIndex(int i) => selectedImageIndex.value = i;

  void resetSelection() {
    selectedSize.value = null;
    selectedColorIndex.value = 0;
    quantity.value = 1;
    selectedImageIndex.value = 0;
  }

  Future<void> trackView(String id) async {
    final a = Get.find<AuthController>();
    if (a.uid == null || a.user.value == null) return;
    final v = List<String>.from(a.user.value!.recentlyViewed)..remove(id)..insert(0, id);
    if (v.length > 20) v.removeLast();
    await Get.find<AuthRepository>().updateProfile(a.uid!, {'recentlyViewed': v});
  }
}
