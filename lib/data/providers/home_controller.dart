import 'package:get/get.dart';
import '../models/models.dart';
import '../repositories/product_repository.dart';

class HomeController extends GetxController {
  final _repo = Get.find<ProductRepository>();
  final trending = <ProductModel>[].obs;
  final newArrivals = <ProductModel>[].obs;
  final bestSellers = <ProductModel>[].obs;
  final flashSale = <ProductModel>[].obs;
  final featured = <ProductModel>[].obs;
  final isLoading = true.obs;
  final isRefreshing = false.obs;

  @override
  void onInit() { super.onInit(); loadAllSections(); }

  Future<void> loadAllSections() async {
    try { isLoading.value = true;
      final r = await Future.wait([_repo.getTrending(), _repo.getNewArrivals(), _repo.getBestSellers(), _repo.getFlashSale(), _repo.getFeatured()]);
      trending.value = r[0]; newArrivals.value = r[1]; bestSellers.value = r[2]; flashSale.value = r[3]; featured.value = r[4];
    } catch (e) { Get.snackbar('Error', 'Failed to load: $e', snackPosition: SnackPosition.BOTTOM);
    } finally { isLoading.value = false; }
  }

  Future<void> refreshAll() async { isRefreshing.value = true; await loadAllSections(); isRefreshing.value = false; }
}
