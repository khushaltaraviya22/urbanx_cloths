import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import '../../core/services/firebase_service.dart';

// ━━━━━━━━━━━━━━━━ Cart Repository ━━━━━━━━━━━━━━━━

class CartRepository {
  final _fb = Get.find<FirebaseService>();

  Stream<List<CartItemModel>> streamCart(String uid) =>
      _fb.cartRef(uid).snapshots().map((s) => s.docs.map((d) => CartItemModel.fromFirestore(d)).toList());

  Future<List<CartItemModel>> getCart(String uid) async {
    final snap = await _fb.cartRef(uid).get();
    return snap.docs.map((d) => CartItemModel.fromFirestore(d)).toList();
  }

  Future<void> addToCart(String uid, CartItemModel item) async {
    final docId = '${item.productId}_${item.size}_${item.color}';
    final existing = await _fb.cartRef(uid).doc(docId).get();
    if (existing.exists) {
      await _fb.cartRef(uid).doc(docId).update({'quantity': FieldValue.increment(item.quantity)});
    } else {
      await _fb.cartRef(uid).doc(docId).set(item.toFirestore());
    }
  }

  Future<void> updateQty(String uid, String docId, int qty) async {
    if (qty <= 0) { await remove(uid, docId); return; }
    await _fb.cartRef(uid).doc(docId).update({'quantity': qty});
  }

  Future<void> remove(String uid, String docId) => _fb.cartRef(uid).doc(docId).delete();

  Future<void> clearCart(String uid) async {
    final snap = await _fb.cartRef(uid).get();
    final batch = _fb.firestore.batch();
    for (final doc in snap.docs) batch.delete(doc.reference);
    await batch.commit();
  }
}

// ━━━━━━━━━━━━━━━━ Order Repository ━━━━━━━━━━━━━━━━

class OrderRepository {
  final _fb = Get.find<FirebaseService>();

  Future<String> placeOrder(OrderModel order) async {
    final id = 'ORD_${DateTime.now().millisecondsSinceEpoch}';
    await _fb.ordersRef.doc(id).set(order.toFirestore());
    await Get.find<CartRepository>().clearCart(order.userId);
    for (final item in order.items) {
      await _fb.productsRef.doc(item.productId).update({'totalSold': FieldValue.increment(item.quantity)});
    }
    return id;
  }

  Future<List<OrderModel>> getUserOrders(String uid, {int limit = 15}) async {
    final snap = await _fb.ordersRef.where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true).limit(limit).get();
    return snap.docs.map((d) => OrderModel.fromFirestore(d)).toList();
  }

  Future<OrderModel?> getOrder(String id) async {
    final doc = await _fb.ordersRef.doc(id).get();
    return doc.exists ? OrderModel.fromFirestore(doc) : null;
  }

  Stream<OrderModel?> streamOrder(String id) =>
      _fb.ordersRef.doc(id).snapshots().map((d) => d.exists ? OrderModel.fromFirestore(d) : null);

  Future<void> updateStatus(String id, {required String status, String? note, String? tracking}) async {
    final updates = <String, dynamic>{
      'orderStatus': status,
      'statusHistory': FieldValue.arrayUnion([{'status': status, 'timestamp': Timestamp.fromDate(DateTime.now()), 'note': note}]),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };
    if (tracking != null) updates['trackingNumber'] = tracking;
    if (status == 'shipped') updates['estimatedDelivery'] = Timestamp.fromDate(DateTime.now().add(const Duration(days: 5)));
    if (status == 'delivered') updates['paymentStatus'] = 'completed';
    await _fb.ordersRef.doc(id).update(updates);
  }

  Future<List<OrderModel>> getAllOrders({String? status, int limit = 20}) async {
    Query q = _fb.ordersRef.orderBy('createdAt', descending: true);
    if (status != null) q = q.where('orderStatus', isEqualTo: status);
    final snap = await q.limit(limit).get();
    return snap.docs.map((d) => OrderModel.fromFirestore(d)).toList();
  }

  Future<Map<String, dynamic>> getStats() async {
    final startOfMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
    final snap = await _fb.ordersRef.where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth)).get();
    double rev = 0; int pending = 0;
    for (final doc in snap.docs) {
      final d = doc.data() as Map<String, dynamic>;
      rev += (d['totalAmount'] ?? 0).toDouble();
      if (d['orderStatus'] == 'placed' || d['orderStatus'] == 'confirmed') pending++;
    }
    return {'totalRevenue': rev, 'totalOrders': snap.docs.length, 'pendingOrders': pending, 'averageOrderValue': snap.docs.isNotEmpty ? rev / snap.docs.length : 0};
  }
}

// ━━━━━━━━━━━━━━━━ Wishlist Repository ━━━━━━━━━━━━━━━━

class WishlistRepository {
  final _fb = Get.find<FirebaseService>();

  Stream<List<String>> streamIds(String uid) =>
      _fb.wishlistRef(uid).snapshots().map((s) => s.docs.map((d) => d.id).toList());

  Future<List<String>> getIds(String uid) async {
    final snap = await _fb.wishlistRef(uid).get();
    return snap.docs.map((d) => d.id).toList();
  }

  Future<void> add(String uid, String productId) =>
      _fb.wishlistRef(uid).doc(productId).set({'productId': productId, 'addedAt': Timestamp.fromDate(DateTime.now())});

  Future<void> remove(String uid, String productId) =>
      _fb.wishlistRef(uid).doc(productId).delete();

  Future<bool> toggle(String uid, String productId) async {
    final doc = await _fb.wishlistRef(uid).doc(productId).get();
    if (doc.exists) { await remove(uid, productId); return false; }
    await add(uid, productId);
    return true;
  }
}

// ━━━━━━━━━━━━━━━━ Review Repository ━━━━━━━━━━━━━━━━

class ReviewRepository {
  final _fb = Get.find<FirebaseService>();

  Future<List<ReviewModel>> getProductReviews(String productId, {int limit = 10}) async {
    final snap = await _fb.reviewsRef.where('productId', isEqualTo: productId)
        .orderBy('createdAt', descending: true).limit(limit).get();
    return snap.docs.map((d) => ReviewModel.fromFirestore(d)).toList();
  }

  Future<void> addReview(ReviewModel review) async {
    await _fb.reviewsRef.add(review.toFirestore());
    final allReviews = await _fb.reviewsRef.where('productId', isEqualTo: review.productId).get();
    double total = 0;
    for (final d in allReviews.docs) total += ((d.data() as Map)['rating'] ?? 0).toDouble();
    final avg = total / allReviews.docs.length;
    await _fb.productsRef.doc(review.productId).update({'averageRating': double.parse(avg.toStringAsFixed(1)), 'totalReviews': allReviews.docs.length});
  }
}
