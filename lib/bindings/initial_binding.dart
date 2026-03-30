import 'package:get/get.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/product_repository.dart';
import '../data/repositories/cart_repository.dart';
import '../core/services/firebase_service.dart';
import '../core/services/cloudinary_service.dart';
import '../data/providers/auth_controller.dart';
import '../data/providers/product_controller.dart';
import '../data/providers/cart_controller.dart';
import '../data/providers/wishlist_controller.dart';
import '../data/providers/order_controller.dart';
import '../data/providers/search_controller.dart';
import '../data/providers/home_controller.dart';
import '../data/providers/category_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(FirebaseService(), permanent: true);
    Get.put(CloudinaryService(), permanent: true);

    Get.put(AuthRepository(), permanent: true);
    Get.put(ProductRepository(), permanent: true);
    Get.put(CartRepository(), permanent: true);
    Get.put(OrderRepository(), permanent: true);
    Get.put(WishlistRepository(), permanent: true);
    Get.put(ReviewRepository(), permanent: true);

    Get.put(AuthController(), permanent: true);
    Get.put(CartController(), permanent: true);
    Get.put(WishlistController(), permanent: true);
  }
}

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AuthController());
  }
}

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => CategoryController());
    Get.lazyPut(() => ProductController());
    Get.lazyPut(() => AppSearchController());
  }
}

class ProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ProductController());
  }
}

class CartBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CartController());
  }
}

class OrderBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => OrderController());
  }
}
