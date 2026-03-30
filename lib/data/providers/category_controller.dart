import 'package:get/get.dart';
import '../models/models.dart';
import '../repositories/product_repository.dart';

class CategoryController extends GetxController {
  final _repo = Get.find<ProductRepository>();
  final categories = <CategoryModel>[].obs;
  final categoryProducts = <ProductModel>[].obs;
  final isLoading = true.obs;
  final selectedSort = 'newest'.obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  // Future<void> loadCategories() async {
  //   try {
  //     isLoading.value = true;
  //     categories.value = await _repo.getParentCategories();
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  Future<void> loadCategories() async {
    try {
      isLoading.value = true;

      final result = await _repo.getParentCategories();
      categories.assignAll(result); // better than .value =

    } catch (e) {
      print("Error loading categories: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCategoryProducts(String id, {String? sort}) async {
    try {
      isLoading.value = true;
      if (sort != null) selectedSort.value = sort;
      categoryProducts.value = await _repo.getByCategory(id, sortBy: selectedSort.value);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadByPath(String slug) async {
    try {
      isLoading.value = true;
      categoryProducts.value = await _repo.getByCategoryPath(slug);
    } finally {
      isLoading.value = false;
    }
  }
}
