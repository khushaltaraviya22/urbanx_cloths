import 'package:get/get.dart';
import '../models/models.dart';
import '../repositories/cart_repository.dart';
import '../repositories/product_repository.dart';
import 'auth_controller.dart';

class WishlistController extends GetxController {
  final _repo = Get.find<WishlistRepository>();
  final _auth = Get.find<AuthController>();
  final _productRepo = Get.find<ProductRepository>();

  final wishlistIds = <String>[].obs;
  final wishlistProducts = <ProductModel>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    ever(_auth.firebaseUser, (_) => _listen());
    _listen();
  }

  void _listen() {
    final uid = _auth.uid;
    if (uid == null) { wishlistIds.clear(); wishlistProducts.clear(); return; }
    _repo.streamIds(uid).listen((ids) {
      wishlistIds.value = ids;
    });
  }

  bool isWishlisted(String productId) => wishlistIds.contains(productId);

  Future<void> toggle(String productId) async {
    final uid = _auth.uid;
    if (uid == null) {
      Get.snackbar('Login', 'Please login to save items', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    final added = await _repo.toggle(uid, productId);
    if (added) {
      if (!wishlistIds.contains(productId)) wishlistIds.add(productId);
      Get.snackbar('Saved', 'Added to wishlist', snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 1));
    } else {
      wishlistIds.remove(productId);
      wishlistProducts.removeWhere((p) => p.id == productId);
    }
  }

  Future<void> loadProducts() async {
    if (wishlistIds.isEmpty) { wishlistProducts.clear(); return; }
    isLoading.value = true;
    try {
      wishlistProducts.value = await _productRepo.getByIds(wishlistIds);
    } catch (e) {
      // Silently handle
    } finally {
      isLoading.value = false;
    }
  }
}
