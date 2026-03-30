import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';
import '../../core/services/firebase_service.dart';
import '../../core/services/notification_service.dart';

class AuthRepository {
  final _fb = Get.find<FirebaseService>();

  Stream<User?> get authStateChanges => _fb.authStateChanges;
  User? get currentUser => _fb.currentUser;

  Future<UserModel> signUp({required String email, required String password, required String displayName}) async {
    try {
      final cred = await _fb.auth.createUserWithEmailAndPassword(email: email, password: password);
      await cred.user?.updateDisplayName(displayName);
      final token = await NotificationService.getToken();
      final user = UserModel(
        uid: cred.user!.uid, email: email, displayName: displayName,
        fcmToken: token, createdAt: DateTime.now(), updatedAt: DateTime.now(),
      );
      await _fb.usersRef.doc(user.uid).set(user.toFirestore());
      await NotificationService.subscribeToTopic('all_users');
      return user;
    } on FirebaseAuthException catch (e) {
      throw _mapErr(e);
    }
  }

  Future<UserModel> signIn({required String email, required String password}) async {
    try {
      final cred = await _fb.auth.signInWithEmailAndPassword(email: email, password: password);
      final token = await NotificationService.getToken();
      await _fb.usersRef.doc(cred.user!.uid).update({
        'fcmToken': token, 'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
      final doc = await _fb.usersRef.doc(cred.user!.uid).get();
      return UserModel.fromFirestore(doc);
    } on FirebaseAuthException catch (e) {
      throw _mapErr(e);
    }
  }

  Future<void> signOut() => _fb.auth.signOut();

  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _fb.usersRef.doc(uid).get();
    return doc.exists ? UserModel.fromFirestore(doc) : null;
  }

  Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.fromDate(DateTime.now());
    await _fb.usersRef.doc(uid).update(data);
  }

  Future<void> resetPassword(String email) => _fb.auth.sendPasswordResetEmail(email: email);

  Stream<UserModel?> streamUser(String uid) =>
      _fb.usersRef.doc(uid).snapshots().map((d) => d.exists ? UserModel.fromFirestore(d) : null);

  String _mapErr(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password': return 'Password is too weak.';
      case 'email-already-in-use': return 'Account already exists.';
      case 'user-not-found': return 'No account with this email.';
      case 'wrong-password': return 'Incorrect password.';
      case 'invalid-email': return 'Invalid email address.';
      case 'too-many-requests': return 'Too many attempts. Try later.';
      default: return 'Auth error: ${e.message}';
    }
  }
}
