import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  User? get currentUser => auth.currentUser;
  String? get currentUserId => auth.currentUser?.uid;
  bool get isLoggedIn => auth.currentUser != null;
  Stream<User?> get authStateChanges => auth.authStateChanges();

  CollectionReference get usersRef => firestore.collection('users');
  CollectionReference get productsRef => firestore.collection('products');
  CollectionReference get categoriesRef => firestore.collection('categories');
  CollectionReference get ordersRef => firestore.collection('orders');
  CollectionReference get reviewsRef => firestore.collection('reviews');

  CollectionReference cartRef(String uid) => usersRef.doc(uid).collection('cart');
  CollectionReference wishlistRef(String uid) => usersRef.doc(uid).collection('wishlist');
}
