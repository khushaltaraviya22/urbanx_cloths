import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/providers/auth_controller.dart';
import '../../../routes/app_routes.dart';

class LoginScreen extends GetView<AuthController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final obscure = true.obs;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),
                Center(
                  child: Column(children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(18)),
                      child: Center(
                          child: Text('UX',
                              style: GoogleFonts.playfairDisplay(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.white))),
                    ),
                    const SizedBox(height: 16),
                    Text('Welcome Back', style: AppTypography.h1),
                    const SizedBox(height: 4),
                    Text('Sign in to continue shopping',
                        style: AppTypography.bodyMedium
                            .copyWith(color: AppColors.darkGrey)),
                  ]),
                ),
                const SizedBox(height: 48),
                AppTextField(
                  controller: emailCtrl,
                  label: 'Email',
                  hint: 'your@email.com',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Email required';
                    if (!GetUtils.isEmail(v)) return 'Invalid email';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Obx(() => AppTextField(
                      controller: passCtrl,
                      label: 'Password',
                      hint: '••••••••',
                      obscureText: obscure.value,
                      prefixIcon: Icons.lock_outline,
                      suffixIcon: IconButton(
                        icon: Icon(
                            obscure.value
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: AppColors.darkGrey),
                        onPressed: () => obscure.toggle(),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Password required';
                        if (v.length < 6) return 'Min 6 chars';
                        return null;
                      },
                    )),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      if (emailCtrl.text.isNotEmpty) {
                        controller.resetPassword(emailCtrl.text.trim());
                      }
                    },
                    child: Text('Forgot Password?',
                        style: AppTypography.labelMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 24),
                Obx(() => AppButton(
                      text: 'Sign In',
                      isLoading: controller.isLoading.value,
                      width: double.infinity,
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          controller.signIn(
                              email: emailCtrl.text.trim(),
                              password: passCtrl.text);
                        }
                      },
                    )),
                const SizedBox(height: 24),
                Row(children: [
                  const Expanded(child: Divider(color: AppColors.lightGrey)),
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('or continue with',
                          style: AppTypography.labelMedium)),
                  const Expanded(child: Divider(color: AppColors.lightGrey)),
                ]),
                const SizedBox(height: 24),
                Row(children: [
                  Expanded(
                      child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.g_mobiledata, size: 24),
                          label: const Text('Google'),
                          style: OutlinedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14)))),
                  const SizedBox(width: 16),
                  Expanded(
                      child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.apple, size: 20),
                          label: const Text('Apple'),
                          style: OutlinedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14)))),
                ]),
                const SizedBox(height: 32),
                Center(
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Don't have an account? ",
                            style: AppTypography.bodyMedium),
                        GestureDetector(
                          onTap: () => Get.toNamed(AppRoutes.signup),
                          child: Text('Sign Up',
                              style: AppTypography.labelLarge.copyWith(
                                  color: AppColors.accent,
                                  decoration: TextDecoration.underline)),
                        ),
                      ]),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
