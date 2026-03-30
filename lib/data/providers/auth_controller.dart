import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';
import '../repositories/auth_repository.dart';
import '../../routes/app_routes.dart';

class AuthController extends GetxController {
  final _repo = Get.find<AuthRepository>();

  final Rxn<User> firebaseUser = Rxn<User>();
  final Rxn<UserModel> user = Rxn<UserModel>();
  final isLoading = false.obs;
  final isLoggedIn = false.obs;

  @override
  void onInit() {
    super.onInit();
    firebaseUser.bindStream(_repo.authStateChanges);
    ever(firebaseUser, _handleAuthChanged);
  }

  void _handleAuthChanged(User? fbUser) async {
    if (fbUser != null) {
      isLoggedIn.value = true;
      user.value = await _repo.getUserProfile(fbUser.uid);
    } else {
      isLoggedIn.value = false;
      user.value = null;
    }
  }

  String? get uid => firebaseUser.value?.uid;
  bool get isAdmin => user.value?.isAdmin ?? false;

  Future<void> signUp({required String email, required String password, required String name}) async {
    try {
      isLoading.value = true;
      user.value = await _repo.signUp(email: email, password: password, displayName: name);
      Get.offAllNamed(AppRoutes.main);
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      isLoading.value = true;
      user.value = await _repo.signIn(email: email, password: password);
      Get.offAllNamed(AppRoutes.main);
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    user.value = null;
    Get.offAllNamed(AppRoutes.login);
  }

  Future<void> resetPassword(String email) async {
    try {
      await _repo.resetPassword(email);
      Get.snackbar('Success', 'Password reset email sent', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    if (uid == null) return;
    try {
      await _repo.updateProfile(uid!, data);
      user.value = await _repo.getUserProfile(uid!);
      Get.snackbar('Success', 'Profile updated', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }
}
