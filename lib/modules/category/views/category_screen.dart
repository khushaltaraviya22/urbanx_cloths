import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../data/providers/category_controller.dart';
import '../../../routes/app_routes.dart';

class CategoryScreen extends GetView<CategoryController> {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cats = [
      {'name': 'Men', 'icon': Icons.man_outlined, 'count': '245'},
      {'name': 'Women', 'icon': Icons.woman_outlined, 'count': '320'},
      {'name': 'Kids', 'icon': Icons.child_care_outlined, 'count': '128'},
      {'name': 'Accessories', 'icon': Icons.watch_outlined, 'count': '89'},
      {
        'name': 'Footwear',
        'icon': Icons.directions_walk_outlined,
        'count': '156'
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(title: const Text('Categories')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: cats.length,
        itemBuilder: (_, i) {
          final c = cats[i];
          return Container(
            height: 100,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              leading: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14)),
                child: Icon(
                  c['icon'] as IconData,
                  color: AppColors.primary,
                ),
              ),
              title: Text(c['name'] as String, style: AppTypography.h4),
              subtitle: Text('${c['count']} products',
                  style: AppTypography.bodySmall),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => Get.toNamed(
                AppRoutes.categoryProducts,
                arguments: (c['name'] as String).toLowerCase(),
              ),
            ),
          );
        },
      ),
    );
  }
}
