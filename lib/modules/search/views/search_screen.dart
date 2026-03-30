import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/providers/search_controller.dart';
import '../../../routes/app_routes.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(AppSearchController());
    final textCtrl = TextEditingController();

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 20), onPressed: () => Get.back()),
        title: Container(
          height: 44,
          decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(12)),
          child: TextField(
            controller: textCtrl,
            autofocus: true,
            onChanged: ctrl.search,
            style: AppTypography.bodyMedium,
            decoration: InputDecoration(
              hintText: 'Search clothes, brands...',
              hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.mediumGrey),
              prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.darkGrey),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.tune_outlined, size: 22), onPressed: () => _showFilters(context, ctrl)),
        ],
      ),
      body: Obx(() {
        if (ctrl.isSearching.value) return const Center(child: CircularProgressIndicator(color: AppColors.primary));

        if (ctrl.results.isEmpty) {
          return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.search, size: 64, color: AppColors.lightGrey),
            const SizedBox(height: 16),
            Text(ctrl.query.isEmpty ? 'Search for your favorite clothes' : 'No results found',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.darkGrey)),
          ]));
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.58, crossAxisSpacing: 12, mainAxisSpacing: 12),
          itemCount: ctrl.results.length,
          itemBuilder: (_, i) {
            final p = ctrl.results[i];
            return GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.productDetail, arguments: p.id),
              child: Container(
                decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 3, child: Hero(
                    tag: 'product_${p.id}',
                    child: AppCachedImage(
                      imageUrl: p.thumbnailUrl.isNotEmpty ? p.thumbnailUrl : (p.images.isNotEmpty ? p.images.first : ''),
                      width: double.infinity, height: double.infinity, borderRadius: 16,
                    ),
                  )),
                  Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.brand.toUpperCase(), style: AppTypography.sectionHeader.copyWith(fontSize: 9, color: AppColors.mediumGrey)),
                    const SizedBox(height: 2),
                    Text(p.name, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    PriceDisplay(price: p.price, salePrice: p.salePrice),
                  ])),
                ]),
              ),
            );
          },
        );
      }),
    );
  }

  void _showFilters(BuildContext context, AppSearchController ctrl) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Filters', style: AppTypography.h2),
            TextButton(onPressed: ctrl.resetFilters, child: const Text('Reset')),
          ]),
          const SizedBox(height: 16),
          Text('PRICE RANGE', style: AppTypography.sectionHeader),
          Obx(() => RangeSlider(
            values: ctrl.priceRange.value, min: 0, max: 10000, divisions: 100, activeColor: AppColors.primary,
            labels: RangeLabels('₹${ctrl.priceRange.value.start.toInt()}', '₹${ctrl.priceRange.value.end.toInt()}'),
            onChanged: (v) => ctrl.priceRange.value = v,
          )),
          const SizedBox(height: 16),
          Text('SORT BY', style: AppTypography.sectionHeader),
          const SizedBox(height: 8),
          Obx(() => Wrap(spacing: 8, children: ['newest', 'price_low', 'price_high', 'rating', 'popular'].map((s) {
            final sel = ctrl.sortBy.value == s;
            return ChoiceChip(
              label: Text(s.replaceAll('_', ': ').capitalizeFirst!, style: TextStyle(color: sel ? AppColors.white : AppColors.primary, fontSize: 12)),
              selected: sel, selectedColor: AppColors.primary,
              onSelected: (_) => ctrl.sortBy.value = s,
            );
          }).toList())),
          const SizedBox(height: 24),
          AppButton(text: 'Apply Filters', onPressed: () { Get.back(); ctrl.applyFilters(); }, width: double.infinity),
        ]),
      ),
    );
  }
}
