import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_typography.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/services/cloudinary_service.dart';
import '../../data/models/models.dart';
import '../../data/repositories/product_repository.dart';

class AdminAddProductScreen extends StatefulWidget {
  const AdminAddProductScreen({super.key});
  @override
  State<AdminAddProductScreen> createState() => _AdminAddProductScreenState();
}

class _AdminAddProductScreenState extends State<AdminAddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cloud = Get.find<CloudinaryService>();
  final _repo = Get.find<ProductRepository>();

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
  final _stocks = {
    'S': TextEditingController(text: '0'),
    'M': TextEditingController(text: '0'),
    'L': TextEditingController(text: '0'),
    'XL': TextEditingController(text: '0'),
  };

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
    if (_urls.isEmpty && _pending.isEmpty) { Get.snackbar('Error', 'Add at least one image'); return; }
    if (_pending.isNotEmpty) await _upload();
    setState(() => _saving = true);
    try {
      final p = double.parse(_price.text);
      final sp = _salePrice.text.isNotEmpty ? double.parse(_salePrice.text) : null;
      final disc = sp != null ? (((p - sp) / p) * 100).round() : 0;
      final sizes = _stocks.entries.map((e) => SizeStock(size: e.key, stock: int.tryParse(e.value.text) ?? 0)).toList();
      final slug = _name.text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');

      final product = ProductModel(
        id: '', name: _name.text, slug: slug, description: _desc.text, shortDescription: '',
        price: p, salePrice: sp, discount: disc, currency: 'INR', images: _urls,
        thumbnailUrl: _urls.isNotEmpty ? CloudinaryService.getThumbnail(_urls.first) : '',
        categoryId: _cat, categoryPath: [_cat], brand: _brand.text, tags: _tags,
        sizes: sizes, colors: [], material: _material.text, careInstructions: '',
        averageRating: 0, totalReviews: 0, totalSold: 0, viewCount: 0,
        isFeatured: _tags.contains('featured'), isActive: true,
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      );
      await _repo.addProduct(product);
      Get.snackbar('Success', 'Product added!', snackPosition: SnackPosition.BOTTOM);
      Get.back();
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
      appBar: AppBar(title: const Text('Add Product'), leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 20), onPressed: () => Get.back())),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
              if (_pending.isNotEmpty) Container(width: 100, height: 120, decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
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
              value: _cat,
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

            AppButton(text: 'Save Product', onPressed: _save, isLoading: _saving, width: double.infinity, icon: Icons.save_outlined),
            const SizedBox(height: 40),
          ]),
        ),
      ),
    );
  }
}
