import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/providers/category_controller.dart';
import '../../home/widgets/product_card.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categoryId = Get.arguments as String;
    final ctrl = Get.put(CategoryController());
    ctrl.loadByPath(categoryId);

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: Text(categoryId.toUpperCase()),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, size: 20),
            onPressed: () => Get.back()),
      ),
      body: Obx(() {
        if (ctrl.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (ctrl.categoryProducts.isEmpty) {
          return const EmptyState(
            icon: Icons.style_outlined,
            title: 'No products found',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: (ctrl.categoryProducts.length / 2).ceil(),
          itemBuilder: (_, rowIndex) {
            final firstIndex = rowIndex * 2;
            final secondIndex = firstIndex + 1;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  // First Product
                  Expanded(
                    child: ProductCard(
                      product: ctrl.categoryProducts[firstIndex],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Second Product (check if exists)
                  Expanded(
                    child: secondIndex < ctrl.categoryProducts.length
                        ? ProductCard(
                      product: ctrl.categoryProducts[secondIndex],
                    )
                        : const SizedBox(), // empty space if odd count
                  ),
                ],
              ),
            );
          },
        );
        return GridView.builder(
          padding: const EdgeInsets.all(15),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.68,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: ctrl.categoryProducts.length,
          itemBuilder: (_, i) => ProductCard(
            product: ctrl.categoryProducts[i],
          ),
        );
      }),
    );
  }
}
