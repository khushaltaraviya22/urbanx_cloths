import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_typography.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/services/cloudinary_service.dart';
import '../../data/models/models.dart';
import '../../data/repositories/product_repository.dart';

class AdminEditProductScreen extends StatefulWidget {
  const AdminEditProductScreen({super.key});
  @override
  State<AdminEditProductScreen> createState() => _AdminEditProductScreenState();
}

class _AdminEditProductScreenState extends State<AdminEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cloud = Get.find<CloudinaryService>();
  final _repo = Get.find<ProductRepository>();

  late ProductModel _product;

  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _price = TextEditingController();
  final _salePrice = TextEditingController();
  final _brand = TextEditingController();
  final _material = TextEditingController();

  List<String> _urls = [];
  List<XFile> _pending = [];
  bool _uploading = false, _saving = false;
  String _cat = 'men';
  List<String> _tags = [];
  bool _isActive = true;
  bool _isFeatured = false;
  final _stocks = <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    _product = Get.arguments as ProductModel;
    _populateFields();
  }

  void _populateFields() {
    _name.text = _product.name;
    _desc.text = _product.description;
    _price.text = _product.price.toStringAsFixed(0);
    _salePrice.text = _product.salePrice?.toStringAsFixed(0) ?? '';
    _brand.text = _product.brand;
    _material.text = _product.material;
    _urls = List.from(_product.images);
    _cat = _product.categoryId;
    _tags = List.from(_product.tags);
    _isActive = _product.isActive;
    _isFeatured = _product.isFeatured;

    // Populate size stocks
    for (final size in ['S', 'M', 'L', 'XL']) {
      final existing = _product.sizes.where((s) => s.size == size);
      _stocks[size] = TextEditingController(
        text: existing.isNotEmpty ? existing.first.stock.toString() : '0',
      );
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _price.dispose();
    _salePrice.dispose();
    _brand.dispose();
    _material.dispose();
    for (final c in _stocks.values) c.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final imgs = await _cloud.pickMultipleImages();
    if (imgs.isNotEmpty) setState(() => _pending.addAll(imgs));
  }

  Future<void> _upload() async {
    if (_pending.isEmpty) return;
    setState(() => _uploading = true);
    try {
      final urls = await _cloud.uploadMultipleImages(_pending, folder: 'products');
      setState(() { _urls.addAll(urls); _pending.clear(); });
      Get.snackbar('Done', '${urls.length} images uploaded', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', '$e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      setState(() => _uploading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_urls.isEmpty && _pending.isEmpty) {
      Get.snackbar('Error', 'Add at least one image', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_pending.isNotEmpty) await _upload();
    setState(() => _saving = true);
    try {
      final p = double.parse(_price.text);
      final sp = _salePrice.text.isNotEmpty ? double.parse(_salePrice.text) : null;
      final disc = sp != null ? (((p - sp) / p) * 100).round() : 0;
      final sizes = _stocks.entries.map((e) => SizeStock(size: e.key, stock: int.tryParse(e.value.text) ?? 0)).toList();
      final slug = _name.text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');

      final data = <String, dynamic>{
        'name': _name.text,
        'slug': slug,
        'description': _desc.text,
        'price': p,
        'salePrice': sp,
        'discount': disc,
        'images': _urls,
        'thumbnailUrl': _urls.isNotEmpty ? CloudinaryService.getThumbnail(_urls.first) : '',
        'categoryId': _cat,
        'categoryPath': [_cat],
        'brand': _brand.text,
        'tags': _tags,
        'sizes': sizes.map((s) => s.toMap()).toList(),
        'material': _material.text,
        'isFeatured': _isFeatured || _tags.contains('featured'),
        'isActive': _isActive,
      };

      await _repo.updateProduct(_product.id, data);
      Get.snackbar('Success', 'Product updated!', snackPosition: SnackPosition.BOTTOM);
      Get.back(result: true);
    } catch (e) {
      Get.snackbar('Error', '$e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Edit Product'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 20), onPressed: () => Get.back()),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Active toggle
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(12)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Product Status', style: AppTypography.labelLarge),
                    const SizedBox(height: 2),
                    Text(_isActive ? 'Visible to customers' : 'Hidden from store', style: AppTypography.bodySmall),
                  ]),
                  Switch(
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                    activeColor: AppColors.success,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Images
            Text('PRODUCT IMAGES', style: AppTypography.sectionHeader),
            const SizedBox(height: 12),
            SizedBox(height: 120, child: ListView(scrollDirection: Axis.horizontal, children: [
              GestureDetector(onTap: _pick, child: Container(width: 100, height: 120, margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.lightGrey)),
                child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_photo_alternate_outlined, color: AppColors.darkGrey, size: 28), SizedBox(height: 4), Text('Add', style: TextStyle(fontSize: 12, color: AppColors.darkGrey))]))),
              ..._urls.map((u) => Container(width: 100, height: 120, margin: const EdgeInsets.only(right: 10), child: Stack(children: [
                AppCachedImage(imageUrl: u, width: 100, height: 120, borderRadius: 12),
                Positioned(top: 4, right: 4, child: GestureDetector(onTap: () => setState(() => _urls.remove(u)),
                  child: Container(width: 24, height: 24, decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle), child: const Icon(Icons.close, size: 14, color: AppColors.white)))),
              ]))),
              if (_pending.isNotEmpty) Container(width: 100, height: 120, decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Center(child: Text('${_pending.length}\npending', textAlign: TextAlign.center, style: AppTypography.labelMedium))),
            ])),
            if (_pending.isNotEmpty) ...[const SizedBox(height: 8), AppButton(text: 'Upload ${_pending.length} Images', onPressed: _upload, isLoading: _uploading, icon: Icons.cloud_upload_outlined)],
            const SizedBox(height: 24),

            // Fields
            AppTextField(controller: _name, label: 'Product Name', validator: (v) => v == null || v.isEmpty ? 'Required' : null),
            const SizedBox(height: 12),
            AppTextField(controller: _desc, label: 'Description', maxLines: 3),
            const SizedBox(height: 12),
            AppTextField(controller: _brand, label: 'Brand', validator: (v) => v == null || v.isEmpty ? 'Required' : null),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: AppTextField(controller: _price, label: 'Price (₹)', keyboardType: TextInputType.number, validator: (v) => v == null || v.isEmpty ? 'Required' : null)),
              const SizedBox(width: 12),
              Expanded(child: AppTextField(controller: _salePrice, label: 'Sale Price', keyboardType: TextInputType.number)),
            ]),
            const SizedBox(height: 16),

            // Category
            DropdownButtonFormField<String>(
              value: ['men', 'women', 'kids', 'accessories'].contains(_cat) ? _cat : 'men',
              decoration: InputDecoration(filled: true, fillColor: AppColors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              items: ['men', 'women', 'kids', 'accessories'].map((c) => DropdownMenuItem(value: c, child: Text(c.capitalizeFirst!))).toList(),
              onChanged: (v) => setState(() => _cat = v!),
            ),
            const SizedBox(height: 16),

            // Tags
            Wrap(spacing: 8, runSpacing: 8, children: ['trending', 'new_arrival', 'best_seller', 'flash_sale', 'featured'].map((t) {
              final sel = _tags.contains(t);
              return FilterChip(selected: sel, label: Text(t.replaceAll('_', ' ').toUpperCase()),
                onSelected: (v) => setState(() => v ? _tags.add(t) : _tags.remove(t)),
                selectedColor: AppColors.primary, checkmarkColor: AppColors.white,
                labelStyle: TextStyle(color: sel ? AppColors.white : AppColors.primary, fontSize: 11, fontWeight: FontWeight.w600));
            }).toList()),
            const SizedBox(height: 16),

            // Sizes & Stock
            Text('SIZES & STOCK', style: AppTypography.sectionHeader),
            const SizedBox(height: 8),
            ..._stocks.entries.map((e) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
              Container(width: 50, height: 44, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                child: Center(child: Text(e.key, style: AppTypography.labelLarge.copyWith(color: AppColors.white)))),
              const SizedBox(width: 12),
              Expanded(child: AppTextField(controller: e.value, label: 'Stock', keyboardType: TextInputType.number)),
            ]))),
            const SizedBox(height: 12),
            AppTextField(controller: _material, label: 'Material'),
            const SizedBox(height: 32),

            AppButton(text: 'Update Product', onPressed: _save, isLoading: _saving, width: double.infinity, icon: Icons.save_outlined),
            const SizedBox(height: 40),
          ]),
        ),
      ),
    );
  }
}
