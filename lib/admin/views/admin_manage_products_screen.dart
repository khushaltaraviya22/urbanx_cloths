import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_typography.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/models.dart';
import '../../data/repositories/product_repository.dart';
import '../../routes/app_routes.dart';

class AdminManageProductsScreen extends StatefulWidget {
  const AdminManageProductsScreen({super.key});
  @override
  State<AdminManageProductsScreen> createState() => _AdminManageProductsScreenState();
}

class _AdminManageProductsScreenState extends State<AdminManageProductsScreen> {
  final _repo = Get.find<ProductRepository>();
  List<ProductModel> _products = [];
  List<ProductModel> _filtered = [];
  bool _loading = true;
  String _searchQuery = '';
  String _selectedFilter = 'all';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _loading = true);
    try {
      _products = await _repo.getProducts(limit: 100);
      _applyFilters();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load products: $e', snackPosition: SnackPosition.BOTTOM);
    }
    if (mounted) setState(() => _loading = false);
  }

  void _applyFilters() {
    _filtered = List.from(_products);

    // Search filter
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      _filtered = _filtered.where((p) =>
        p.name.toLowerCase().contains(q) ||
        p.brand.toLowerCase().contains(q) ||
        p.categoryId.toLowerCase().contains(q)
      ).toList();
    }

    // Status filter
    if (_selectedFilter == 'active') {
      _filtered = _filtered.where((p) => p.isActive).toList();
    } else if (_selectedFilter == 'inactive') {
      _filtered = _filtered.where((p) => !p.isActive).toList();
    } else if (_selectedFilter == 'on_sale') {
      _filtered = _filtered.where((p) => p.isOnSale).toList();
    } else if (_selectedFilter == 'out_of_stock') {
      _filtered = _filtered.where((p) => !p.isInStock).toList();
    }

    if (mounted) setState(() {});
  }

  Future<void> _toggleActive(ProductModel product) async {
    try {
      await _repo.updateProduct(product.id, {'isActive': !product.isActive});
      Get.snackbar('Success', product.isActive ? 'Product deactivated' : 'Product activated', snackPosition: SnackPosition.BOTTOM);
      await _loadProducts();
    } catch (e) {
      Get.snackbar('Error', 'Failed to update: $e', snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> _deleteProduct(ProductModel product) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Product', style: AppTypography.h4),
        content: Text('Are you sure you want to delete "${product.name}"? This action cannot be undone.', style: AppTypography.bodyMedium),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('Cancel', style: AppTypography.labelLarge.copyWith(color: AppColors.darkGrey))),
          TextButton(onPressed: () => Get.back(result: true), child: Text('Delete', style: AppTypography.labelLarge.copyWith(color: AppColors.error))),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await _repo.deleteProduct(product.id);
        Get.snackbar('Deleted', '${product.name} removed', snackPosition: SnackPosition.BOTTOM);
        await _loadProducts();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete: $e', snackPosition: SnackPosition.BOTTOM);
      }
    }
  }

  void _editProduct(ProductModel product) {
    Get.toNamed(AppRoutes.adminEditProduct, arguments: product)?.then((_) => _loadProducts());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Manage Products'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 20), onPressed: () => Get.back()),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 24),
            onPressed: () => Get.toNamed(AppRoutes.adminAddProduct)?.then((_) => _loadProducts()),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (v) {
                    _searchQuery = v;
                    _applyFilters();
                  },
                  style: AppTypography.bodyMedium,
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.mediumGrey),
                    prefixIcon: const Icon(Icons.search, color: AppColors.mediumGrey, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18, color: AppColors.mediumGrey),
                            onPressed: () {
                              _searchController.clear();
                              _searchQuery = '';
                              _applyFilters();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.offWhite,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                // Filter chips
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterChip('All', 'all', _selectedFilter, (v) { _selectedFilter = v; _applyFilters(); }),
                      _FilterChip('Active', 'active', _selectedFilter, (v) { _selectedFilter = v; _applyFilters(); }),
                      _FilterChip('Inactive', 'inactive', _selectedFilter, (v) { _selectedFilter = v; _applyFilters(); }),
                      _FilterChip('On Sale', 'on_sale', _selectedFilter, (v) { _selectedFilter = v; _applyFilters(); }),
                      _FilterChip('Out of Stock', 'out_of_stock', _selectedFilter, (v) { _selectedFilter = v; _applyFilters(); }),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Text('${_filtered.length} products', style: AppTypography.bodySmall),
              ],
            ),
          ),

          // Product list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _filtered.isEmpty
                    ? EmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: 'No Products Found',
                        subtitle: _searchQuery.isNotEmpty ? 'Try a different search term' : 'Add your first product',
                        actionText: 'Add Product',
                        onAction: () => Get.toNamed(AppRoutes.adminAddProduct)?.then((_) => _loadProducts()),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadProducts,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) => _ProductCard(
                            product: _filtered[i],
                            onEdit: () => _editProduct(_filtered[i]),
                            onDelete: () => _deleteProduct(_filtered[i]),
                            onToggleActive: () => _toggleActive(_filtered[i]),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label, value, selected;
  final ValueChanged<String> onSelected;
  const _FilterChip(this.label, this.value, this.selected, this.onSelected);

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selected;
    return GestureDetector(
      onTap: () => onSelected(value),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.lightGrey),
        ),
        child: Text(label, style: AppTypography.labelMedium.copyWith(
          color: isSelected ? AppColors.white : AppColors.darkGrey,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        )),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onEdit, onDelete, onToggleActive;
  const _ProductCard({required this.product, required this.onEdit, required this.onDelete, required this.onToggleActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Product image
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: product.thumbnailUrl.isNotEmpty
                  ? AppCachedImage(imageUrl: product.thumbnailUrl, width: 70, height: 70)
                  : Container(
                      width: 70, height: 70,
                      color: AppColors.lightGrey,
                      child: const Icon(Icons.image_outlined, color: AppColors.mediumGrey),
                    ),
            ),
            const SizedBox(width: 12),

            // Product info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(product.name, style: AppTypography.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: product.isActive ? AppColors.success.withValues(alpha: 0.1) : AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          product.isActive ? 'Active' : 'Inactive',
                          style: AppTypography.labelSmall.copyWith(
                            color: product.isActive ? AppColors.success : AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${product.brand} • ${product.categoryId.capitalizeFirst}', style: AppTypography.bodySmall),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '₹${product.effectivePrice.toStringAsFixed(0)}',
                        style: AppTypography.labelLarge.copyWith(
                          color: product.isOnSale ? AppColors.saleBadge : AppColors.primary,
                        ),
                      ),
                      if (product.isOnSale) ...[
                        const SizedBox(width: 6),
                        Text('₹${product.price.toStringAsFixed(0)}', style: AppTypography.priceStrikethrough.copyWith(fontSize: 12)),
                      ],
                      const Spacer(),
                      Text('Stock: ${product.sizes.fold<int>(0, (s, sz) => s + sz.stock)}',
                        style: AppTypography.bodySmall.copyWith(
                          color: product.isInStock ? AppColors.darkGrey : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Action buttons
                  Row(
                    children: [
                      _ActionBtn(Icons.edit_outlined, 'Edit', AppColors.info, onEdit),
                      const SizedBox(width: 8),
                      _ActionBtn(
                        product.isActive ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        product.isActive ? 'Hide' : 'Show',
                        AppColors.warning,
                        onToggleActive,
                      ),
                      const SizedBox(width: 8),
                      _ActionBtn(Icons.delete_outline, 'Delete', AppColors.error, onDelete),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn(this.icon, this.label, this.color, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}
