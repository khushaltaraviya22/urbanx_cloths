import 'package:cloud_firestore/cloud_firestore.dart';

// ━━━━━━━━━━━━━━━━ Product Model ━━━━━━━━━━━━━━━━

class SizeStock {
  final String size;
  final int stock;
  const SizeStock({required this.size, required this.stock});
  factory SizeStock.fromMap(Map<String, dynamic> m) => SizeStock(size: m['size'] ?? '', stock: m['stock'] ?? 0);
  Map<String, dynamic> toMap() => {'size': size, 'stock': stock};
}

class ProductColor {
  final String name;
  final String hex;
  const ProductColor({required this.name, required this.hex});
  factory ProductColor.fromMap(Map<String, dynamic> m) => ProductColor(name: m['name'] ?? '', hex: m['hex'] ?? '#000');
  Map<String, dynamic> toMap() => {'name': name, 'hex': hex};
}

class ProductModel {
  final String id;
  final String name;
  final String slug;
  final String description;
  final String shortDescription;
  final double price;
  final double? salePrice;
  final int discount;
  final String currency;
  final List<String> images;
  final String thumbnailUrl;
  final String categoryId;
  final List<String> categoryPath;
  final String brand;
  final List<String> tags;
  final List<SizeStock> sizes;
  final List<ProductColor> colors;
  final String material;
  final String careInstructions;
  final double averageRating;
  final int totalReviews;
  final int totalSold;
  final int viewCount;
  final bool isFeatured;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductModel({
    required this.id, required this.name, required this.slug, required this.description,
    required this.shortDescription, required this.price, this.salePrice, required this.discount,
    required this.currency, required this.images, required this.thumbnailUrl, required this.categoryId,
    required this.categoryPath, required this.brand, required this.tags, required this.sizes,
    required this.colors, required this.material, required this.careInstructions,
    required this.averageRating, required this.totalReviews, required this.totalSold,
    required this.viewCount, required this.isFeatured, required this.isActive,
    required this.createdAt, required this.updatedAt,
  });

  bool get isOnSale => salePrice != null && salePrice! < price;
  double get effectivePrice => salePrice ?? price;
  bool get isInStock => sizes.any((s) => s.stock > 0);

  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: doc.id, name: d['name'] ?? '', slug: d['slug'] ?? '',
      description: d['description'] ?? '', shortDescription: d['shortDescription'] ?? '',
      price: (d['price'] ?? 0).toDouble(), salePrice: d['salePrice']?.toDouble(),
      discount: d['discount'] ?? 0, currency: d['currency'] ?? 'INR',
      images: List<String>.from(d['images'] ?? []), thumbnailUrl: d['thumbnailUrl'] ?? '',
      categoryId: d['categoryId'] ?? '', categoryPath: List<String>.from(d['categoryPath'] ?? []),
      brand: d['brand'] ?? '', tags: List<String>.from(d['tags'] ?? []),
      sizes: (d['sizes'] as List?)?.map((s) => SizeStock.fromMap(s)).toList() ?? [],
      colors: (d['colors'] as List?)?.map((c) => ProductColor.fromMap(c)).toList() ?? [],
      material: d['material'] ?? '', careInstructions: d['careInstructions'] ?? '',
      averageRating: (d['averageRating'] ?? 0).toDouble(), totalReviews: d['totalReviews'] ?? 0,
      totalSold: d['totalSold'] ?? 0, viewCount: d['viewCount'] ?? 0,
      isFeatured: d['isFeatured'] ?? false, isActive: d['isActive'] ?? true,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name, 'slug': slug, 'description': description, 'shortDescription': shortDescription,
    'price': price, 'salePrice': salePrice, 'discount': discount, 'currency': currency,
    'images': images, 'thumbnailUrl': thumbnailUrl, 'categoryId': categoryId,
    'categoryPath': categoryPath, 'brand': brand, 'tags': tags,
    'sizes': sizes.map((s) => s.toMap()).toList(), 'colors': colors.map((c) => c.toMap()).toList(),
    'material': material, 'careInstructions': careInstructions,
    'averageRating': averageRating, 'totalReviews': totalReviews, 'totalSold': totalSold,
    'viewCount': viewCount, 'isFeatured': isFeatured, 'isActive': isActive,
    'createdAt': Timestamp.fromDate(createdAt), 'updatedAt': Timestamp.fromDate(DateTime.now()),
  };
}

// ━━━━━━━━━━━━━━━━ User Model ━━━━━━━━━━━━━━━━

class Address {
  final String id, label, street, city, state, pincode;
  final bool isDefault;
  Address({required this.id, required this.label, required this.street, required this.city, required this.state, required this.pincode, this.isDefault = false});
  factory Address.fromMap(Map<String, dynamic> m) => Address(id: m['id']??'', label: m['label']??'', street: m['street']??'', city: m['city']??'', state: m['state']??'', pincode: m['pincode']??'', isDefault: m['isDefault']??false);
  Map<String, dynamic> toMap() => {'id': id, 'label': label, 'street': street, 'city': city, 'state': state, 'pincode': pincode, 'isDefault': isDefault};
  String get fullAddress => '$street, $city, $state - $pincode';
}

class UserModel {
  final String uid, email, displayName;
  final String? photoUrl, phone, fcmToken;
  final List<Address> addresses;
  final List<String> recentlyViewed;
  final List<String> preferredCategories;
  final List<String> preferredBrands;
  final String role;
  final DateTime createdAt, updatedAt;

  UserModel({required this.uid, required this.email, required this.displayName, this.photoUrl, this.phone, this.addresses = const [], this.recentlyViewed = const [], this.preferredCategories = const [], this.preferredBrands = const [], this.fcmToken, this.role = 'user', required this.createdAt, required this.updatedAt});

  bool get isAdmin => role == 'admin';

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final prefs = d['preferences'] as Map<String, dynamic>? ?? {};
    return UserModel(
      uid: doc.id, email: d['email'] ?? '', displayName: d['displayName'] ?? '',
      photoUrl: d['photoUrl'], phone: d['phone'],
      addresses: (d['addresses'] as List?)?.map((a) => Address.fromMap(a)).toList() ?? [],
      recentlyViewed: List<String>.from(d['recentlyViewed'] ?? []),
      preferredCategories: List<String>.from(prefs['categories'] ?? []),
      preferredBrands: List<String>.from(prefs['brands'] ?? []),
      fcmToken: d['fcmToken'], role: d['role'] ?? 'user',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'email': email, 'displayName': displayName, 'photoUrl': photoUrl, 'phone': phone,
    'addresses': addresses.map((a) => a.toMap()).toList(), 'recentlyViewed': recentlyViewed,
    'preferences': {'categories': preferredCategories, 'brands': preferredBrands},
    'fcmToken': fcmToken, 'role': role,
    'createdAt': Timestamp.fromDate(createdAt), 'updatedAt': Timestamp.fromDate(DateTime.now()),
  };
}

// ━━━━━━━━━━━━━━━━ Category Model ━━━━━━━━━━━━━━━━

class CategoryModel {
  final String id, name, slug, imageUrl;
  final String? parentId;
  final int order, productCount;
  final bool isActive;

  CategoryModel({required this.id, required this.name, required this.slug, required this.imageUrl, this.parentId, required this.order, this.isActive = true, this.productCount = 0});

  factory CategoryModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CategoryModel(id: doc.id, name: d['name']??'', slug: d['slug']??'', imageUrl: d['imageUrl']??'', parentId: d['parentId'], order: d['order']??0, isActive: d['isActive']??true, productCount: d['productCount']??0);
  }

  Map<String, dynamic> toFirestore() => {'name': name, 'slug': slug, 'imageUrl': imageUrl, 'parentId': parentId, 'order': order, 'isActive': isActive, 'productCount': productCount};
}

// ━━━━━━━━━━━━━━━━ Cart Item ━━━━━━━━━━━━━━━━

class CartItemModel {
  final String productId, productName, thumbnailUrl, size, color;
  int quantity;
  final double price;
  final double? salePrice;
  final DateTime addedAt;

  CartItemModel({required this.productId, required this.productName, required this.thumbnailUrl, required this.size, required this.color, required this.quantity, required this.price, this.salePrice, required this.addedAt});

  double get effectivePrice => salePrice ?? price;
  double get subtotal => effectivePrice * quantity;

  factory CartItemModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CartItemModel(productId: d['productId']??'', productName: d['productName']??'', thumbnailUrl: d['thumbnailUrl']??'', size: d['size']??'', color: d['color']??'', quantity: d['quantity']??1, price: (d['price']??0).toDouble(), salePrice: d['salePrice']?.toDouble(), addedAt: (d['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now());
  }

  Map<String, dynamic> toFirestore() => {'productId': productId, 'productName': productName, 'thumbnailUrl': thumbnailUrl, 'size': size, 'color': color, 'quantity': quantity, 'price': price, 'salePrice': salePrice, 'addedAt': Timestamp.fromDate(addedAt)};
}

// ━━━━━━━━━━━━━━━━ Order Model ━━━━━━━━━━━━━━━━

class OrderItem {
  final String productId, productName, thumbnailUrl, size, color;
  final int quantity;
  final double price, subtotal;

  OrderItem({required this.productId, required this.productName, required this.thumbnailUrl, required this.size, required this.color, required this.quantity, required this.price, required this.subtotal});

  factory OrderItem.fromMap(Map<String, dynamic> m) => OrderItem(productId: m['productId']??'', productName: m['productName']??'', thumbnailUrl: m['thumbnailUrl']??'', size: m['size']??'', color: m['color']??'', quantity: m['quantity']??1, price: (m['price']??0).toDouble(), subtotal: (m['subtotal']??0).toDouble());
  Map<String, dynamic> toMap() => {'productId': productId, 'productName': productName, 'thumbnailUrl': thumbnailUrl, 'size': size, 'color': color, 'quantity': quantity, 'price': price, 'subtotal': subtotal};
}

class StatusHistory {
  final String status;
  final DateTime timestamp;
  final String? note;
  StatusHistory({required this.status, required this.timestamp, this.note});
  factory StatusHistory.fromMap(Map<String, dynamic> m) => StatusHistory(status: m['status']??'', timestamp: (m['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(), note: m['note']);
  Map<String, dynamic> toMap() => {'status': status, 'timestamp': Timestamp.fromDate(timestamp), 'note': note};
}

class OrderModel {
  final String id, userId;
  final List<OrderItem> items;
  final double subtotal, discount, shippingCharge, tax, totalAmount;
  final String? couponCode, trackingNumber;
  final Map<String, dynamic> shippingAddress;
  final String paymentMethod, paymentStatus, orderStatus;
  final List<StatusHistory> statusHistory;
  final DateTime? estimatedDelivery;
  final DateTime createdAt, updatedAt;

  OrderModel({required this.id, required this.userId, required this.items, required this.subtotal, required this.discount, required this.shippingCharge, required this.tax, required this.totalAmount, this.couponCode, required this.shippingAddress, required this.paymentMethod, required this.paymentStatus, required this.orderStatus, required this.statusHistory, this.trackingNumber, this.estimatedDelivery, required this.createdAt, required this.updatedAt});

  int get totalItems => items.fold(0, (s, i) => s + i.quantity);

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return OrderModel(id: doc.id, userId: d['userId']??'', items: (d['items'] as List?)?.map((i) => OrderItem.fromMap(i)).toList() ?? [], subtotal: (d['subtotal']??0).toDouble(), discount: (d['discount']??0).toDouble(), shippingCharge: (d['shippingCharge']??0).toDouble(), tax: (d['tax']??0).toDouble(), totalAmount: (d['totalAmount']??0).toDouble(), couponCode: d['couponCode'], shippingAddress: d['shippingAddress'] ?? {}, paymentMethod: d['paymentMethod']??'cod', paymentStatus: d['paymentStatus']??'pending', orderStatus: d['orderStatus']??'placed', statusHistory: (d['statusHistory'] as List?)?.map((s) => StatusHistory.fromMap(s)).toList() ?? [], trackingNumber: d['trackingNumber'], estimatedDelivery: (d['estimatedDelivery'] as Timestamp?)?.toDate(), createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(), updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now());
  }

  Map<String, dynamic> toFirestore() => {'userId': userId, 'items': items.map((i) => i.toMap()).toList(), 'subtotal': subtotal, 'discount': discount, 'shippingCharge': shippingCharge, 'tax': tax, 'totalAmount': totalAmount, 'couponCode': couponCode, 'shippingAddress': shippingAddress, 'paymentMethod': paymentMethod, 'paymentStatus': paymentStatus, 'orderStatus': orderStatus, 'statusHistory': statusHistory.map((s) => s.toMap()).toList(), 'trackingNumber': trackingNumber, 'estimatedDelivery': estimatedDelivery != null ? Timestamp.fromDate(estimatedDelivery!) : null, 'createdAt': Timestamp.fromDate(createdAt), 'updatedAt': Timestamp.fromDate(DateTime.now())};
}

// ━━━━━━━━━━━━━━━━ Review Model ━━━━━━━━━━━━━━━━

class ReviewModel {
  final String id, productId, userId, userName, title, comment;
  final String? userPhotoUrl;
  final double rating;
  final List<String> images;
  final bool isVerifiedPurchase;
  final int helpfulCount;
  final DateTime createdAt;

  ReviewModel({required this.id, required this.productId, required this.userId, required this.userName, this.userPhotoUrl, required this.rating, required this.title, required this.comment, this.images = const [], this.isVerifiedPurchase = false, this.helpfulCount = 0, required this.createdAt});

  factory ReviewModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ReviewModel(id: doc.id, productId: d['productId']??'', userId: d['userId']??'', userName: d['userName']??'', userPhotoUrl: d['userPhotoUrl'], rating: (d['rating']??0).toDouble(), title: d['title']??'', comment: d['comment']??'', images: List<String>.from(d['images']??[]), isVerifiedPurchase: d['isVerifiedPurchase']??false, helpfulCount: d['helpfulCount']??0, createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now());
  }

  Map<String, dynamic> toFirestore() => {'productId': productId, 'userId': userId, 'userName': userName, 'userPhotoUrl': userPhotoUrl, 'rating': rating, 'title': title, 'comment': comment, 'images': images, 'isVerifiedPurchase': isVerifiedPurchase, 'helpfulCount': helpfulCount, 'createdAt': Timestamp.fromDate(createdAt)};
}
