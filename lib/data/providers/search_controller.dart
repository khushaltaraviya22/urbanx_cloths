import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/models.dart';
import '../repositories/product_repository.dart';

class AppSearchController extends GetxController {
  final _repo = Get.find<ProductRepository>();
  final results = <ProductModel>[].obs;
  final isSearching = false.obs;
  final query = ''.obs;
  final priceRange = const RangeValues(0, 10000).obs;
  final sortBy = 'newest'.obs;
  final Rx<double?> minRating = Rx<double?>(null);

  Future<void> search(String q) async {
    query.value = q;
    if (q.length < 2) { results.clear(); return; }
    try {
      isSearching.value = true;
      results.value = await _repo.search(q);
    } finally {
      isSearching.value = false;
    }
  }

  Future<void> applyFilters() async {
    try {
      isSearching.value = true;
      results.value = await _repo.filter(
        minPrice: priceRange.value.start,
        maxPrice: priceRange.value.end,
        minRating: minRating.value,
        sortBy: sortBy.value,
      );
    } finally {
      isSearching.value = false;
    }
  }

  void resetFilters() {
    priceRange.value = const RangeValues(0, 10000);
    sortBy.value = 'newest';
    minRating.value = null;
  }
}
