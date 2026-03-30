import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import '../../core/services/firebase_service.dart';
import '../../config/constants/api_constants.dart';

class ProductRepository {
  final _fb = Get.find<FirebaseService>();

  // ━━━━━━━━━━ Product Queries ━━━━━━━━━━

  Future<List<ProductModel>> getProducts(
      {DocumentSnapshot? lastDoc,
      int limit = ApiConstants.productsPerPage}) async {
    Query q = _fb.productsRef
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit);
    if (lastDoc != null) q = q.startAfterDocument(lastDoc);
    final snap = await q.get();
    return snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
  }

  Future<ProductModel?> getProduct(String id) async {
    final doc = await _fb.productsRef.doc(id).get();
    if (doc.exists) {
      _fb.productsRef.doc(id).update({'viewCount': FieldValue.increment(1)});
      return ProductModel.fromFirestore(doc);
    }
    return null;
  }

  Future<List<ProductModel>> getByTag(String tag, {int limit = 10}) async {
    final snap = await _fb.productsRef
        .where('isActive', isEqualTo: true)
        .where('tags', arrayContains: tag)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
  }

  Future<List<ProductModel>> getTrending({int limit = 10}) async {
    final snap = await _fb.productsRef
        .where('isActive', isEqualTo: true)
        .where('tags', arrayContains: 'trending')
        .orderBy('totalSold', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
  }

  Future<List<ProductModel>> getNewArrivals({int limit = 10}) async {
    final snap = await _fb.productsRef
        .where('isActive', isEqualTo: true)
        .where('tags', arrayContains: 'new_arrival')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
  }

  Future<List<ProductModel>> getBestSellers({int limit = 10}) async {
    final snap = await _fb.productsRef
        .where('isActive', isEqualTo: true)
        .where('tags', arrayContains: 'best_seller')
        .orderBy('totalSold', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
  }

  Future<List<ProductModel>> getFlashSale({int limit = 10}) async {
    final snap = await _fb.productsRef
        .where('isActive', isEqualTo: true)
        .where('tags', arrayContains: 'flash_sale')
        .orderBy('discount', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
  }

  Future<List<ProductModel>> getFeatured({int limit = 10}) async {
    final snap = await _fb.productsRef
        .where('isActive', isEqualTo: true)
        .where('isFeatured', isEqualTo: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
  }

  // ━━━━━━━━━━ Category ━━━━━━━━━━

  Future<List<ProductModel>> getByCategory(String catId,
      {String? sortBy, int limit = 20}) async {
    Query q = _fb.productsRef
        .where('isActive', isEqualTo: true)
        .where('categoryId', isEqualTo: catId);
    switch (sortBy) {
      case 'price_low':
        q = q.orderBy('price', descending: false);
        break;
      case 'price_high':
        q = q.orderBy('price', descending: true);
        break;
      case 'rating':
        q = q.orderBy('averageRating', descending: true);
        break;
      case 'popular':
        q = q.orderBy('totalSold', descending: true);
        break;
      default:
        q = q.orderBy('createdAt', descending: true);
    }
    final snap = await q.limit(limit).get();
    return snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
  }

  Future<List<ProductModel>> getByCategoryPath(String slug,
      {int limit = 20}) async {
    final snap = await _fb.productsRef
        .where('isActive', isEqualTo: true)
        .where('categoryPath', arrayContains: slug)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
  }

  // ━━━━━━━━━━ Search ━━━━━━━━━━

  Future<List<ProductModel>> search(String query, {int limit = 20}) async {
    final cap =
        query.isNotEmpty ? query[0].toUpperCase() + query.substring(1) : '';
    final snap = await _fb.productsRef
        .where('isActive', isEqualTo: true)
        .orderBy('name')
        .startAt([cap])
        .endAt(['$cap\uf8ff'])
        .limit(limit)
        .get();
    final brandSnap = await _fb.productsRef
        .where('isActive', isEqualTo: true)
        .where('brand', isEqualTo: query)
        .limit(limit)
        .get();
    final ids = <String>{};
    final results = <ProductModel>[];
    for (final doc in [...snap.docs, ...brandSnap.docs]) {
      if (ids.add(doc.id)) results.add(ProductModel.fromFirestore(doc));
    }
    return results;
  }

  Future<List<ProductModel>> filter(
      {String? catId,
      String? brand,
      double? minPrice,
      double? maxPrice,
      double? minRating,
      String? sortBy,
      int limit = 20}) async {
    Query q = _fb.productsRef.where('isActive', isEqualTo: true);
    if (catId != null) q = q.where('categoryId', isEqualTo: catId);
    if (brand != null) q = q.where('brand', isEqualTo: brand);
    if (minPrice != null)
      q = q.where('price', isGreaterThanOrEqualTo: minPrice);
    if (maxPrice != null) q = q.where('price', isLessThanOrEqualTo: maxPrice);
    final snap = await q.limit(limit).get();
    var results = snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
    if (minRating != null)
      results = results.where((p) => p.averageRating >= minRating).toList();
    switch (sortBy) {
      case 'price_low':
        results.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
        break;
      case 'price_high':
        results.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
        break;
      case 'rating':
        results.sort((a, b) => b.averageRating.compareTo(a.averageRating));
        break;
      case 'popular':
        results.sort((a, b) => b.totalSold.compareTo(a.totalSold));
        break;
    }
    return results;
  }

  // ━━━━━━━━━━ AI Recommendations ━━━━━━━━━━

  Future<List<ProductModel>> getRecommendations(
      {required List<String> viewedIds,
      required List<String> prefCats,
      required List<String> prefBrands,
      int limit = 10}) async {
    final exclude = viewedIds.toSet();
    final recs = <ProductModel>[];

    for (final cat in prefCats.take(3)) {
      final snap = await _fb.productsRef
          .where('isActive', isEqualTo: true)
          .where('categoryPath', arrayContains: cat)
          .orderBy('averageRating', descending: true)
          .limit(5)
          .get();
      for (final doc in snap.docs) {
        if (!exclude.contains(doc.id) && recs.length < limit) {
          recs.add(ProductModel.fromFirestore(doc));
          exclude.add(doc.id);
        }
      }
    }
    for (final brand in prefBrands.take(3)) {
      if (recs.length >= limit) break;
      final snap = await _fb.productsRef
          .where('isActive', isEqualTo: true)
          .where('brand', isEqualTo: brand)
          .orderBy('totalSold', descending: true)
          .limit(5)
          .get();
      for (final doc in snap.docs) {
        if (!exclude.contains(doc.id) && recs.length < limit) {
          recs.add(ProductModel.fromFirestore(doc));
          exclude.add(doc.id);
        }
      }
    }
    if (recs.length < limit) {
      final trending = await getTrending(limit: limit - recs.length + 5);
      for (final p in trending) {
        if (!exclude.contains(p.id) && recs.length < limit) {
          recs.add(p);
          exclude.add(p.id);
        }
      }
    }
    return recs.take(limit).toList();
  }

  Future<List<ProductModel>> getByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final snap = await _fb.productsRef
        .where(FieldPath.documentId, whereIn: ids.take(30).toList())
        .get();
    final map = <String, ProductModel>{};
    for (final doc in snap.docs) map[doc.id] = ProductModel.fromFirestore(doc);
    return ids
        .where((id) => map.containsKey(id))
        .map((id) => map[id]!)
        .toList();
  }

  // ━━━━━━━━━━ Categories ━━━━━━━━━━

  Future<List<CategoryModel>> getCategories() async {
    final snap = await _fb.categoriesRef
        .where('isActive', isEqualTo: true)
        .orderBy('order')
        .get();
    return snap.docs.map((d) => CategoryModel.fromFirestore(d)).toList();
  }

  // Future<List<CategoryModel>> getParentCategories() async {
  //   final snap = await _fb.categoriesRef
  //       .where('isActive', isEqualTo: true)
  //       .where('parentId', isNull: true)
  //       .orderBy('order')
  //       .get();
  //   return snap.docs.map((d) => CategoryModel.fromFirestore(d)).toList();
  // }

  Future<List<CategoryModel>> getParentCategories() async {
    try {
      final snap = await _fb.categoriesRef
          .where('isActive', isEqualTo: true)
          .where('parentId', isNull: true)
          .orderBy('order', descending: false) // explicitly defined
          .get();

      return snap.docs
          .map((d) => CategoryModel.fromFirestore(d))
          .toList();
    } catch (e) {
      throw Exception("Failed to fetch categories: $e");
    }
  }

  // ━━━━━━━━━━ Admin CRUD ━━━━━━━━━━

  Future<String> addProduct(ProductModel p) async {
    final ref = await _fb.productsRef.add(p.toFirestore());
    return ref.id;
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.fromDate(DateTime.now());
    await _fb.productsRef.doc(id).update(data);
  }

  Future<void> deleteProduct(String id) async {
    await _fb.productsRef.doc(id).update(
        {'isActive': false, 'updatedAt': Timestamp.fromDate(DateTime.now())});
  }

  Future<String> addCategory(CategoryModel c) async {
    final ref = await _fb.categoriesRef.add(c.toFirestore());
    return ref.id;
  }
}
