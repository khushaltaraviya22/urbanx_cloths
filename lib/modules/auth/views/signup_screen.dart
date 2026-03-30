import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/providers/auth_controller.dart';

class SignupScreen extends GetView<AuthController> {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(), emailCtrl = TextEditingController(),
        passCtrl = TextEditingController(), confirmCtrl = TextEditingController();
    final obscure = true.obs;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 20), onPressed: () => Get.back())),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 20),
              Text('Create\nAccount', style: AppTypography.h1),
              const SizedBox(height: 8),
              Text('Sign up to start your fashion journey', style: AppTypography.bodyMedium.copyWith(color: AppColors.darkGrey)),
              const SizedBox(height: 40),
              AppTextField(controller: nameCtrl, label: 'Full Name', prefixIcon: Icons.person_outline, validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              const SizedBox(height: 16),
              AppTextField(controller: emailCtrl, label: 'Email', keyboardType: TextInputType.emailAddress, prefixIcon: Icons.email_outlined,
                validator: (v) { if (v == null || v.isEmpty) return 'Required'; if (!GetUtils.isEmail(v)) return 'Invalid'; return null; }),
              const SizedBox(height: 16),
              Obx(() => AppTextField(
                controller: passCtrl, label: 'Password', obscureText: obscure.value, prefixIcon: Icons.lock_outline,
                suffixIcon: IconButton(icon: Icon(obscure.value ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20, color: AppColors.darkGrey), onPressed: () => obscure.toggle()),
                validator: (v) { if (v == null || v.isEmpty) return 'Required'; if (v.length < 6) return 'Min 6 chars'; return null; },
              )),
              const SizedBox(height: 16),
              AppTextField(controller: confirmCtrl, label: 'Confirm Password', obscureText: true, prefixIcon: Icons.lock_outline,
                validator: (v) => v != passCtrl.text ? 'Passwords do not match' : null),
              const SizedBox(height: 32),
              Obx(() => AppButton(
                text: 'Create Account', isLoading: controller.isLoading.value, width: double.infinity,
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    controller.signUp(email: emailCtrl.text.trim(), password: passCtrl.text, name: nameCtrl.text.trim());
                  }
                },
              )),
              const SizedBox(height: 16),
              Center(child: Text('By signing up, you agree to our Terms & Privacy Policy', style: AppTypography.bodySmall, textAlign: TextAlign.center)),
              const SizedBox(height: 24),
              Center(
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('Already have an account? ', style: AppTypography.bodyMedium),
                  GestureDetector(onTap: () => Get.back(), child: Text('Sign In', style: AppTypography.labelLarge.copyWith(color: AppColors.accent, decoration: TextDecoration.underline))),
                ]),
              ),
              const SizedBox(height: 32),
            ]),
          ),
        ),
      ),
    );
  }
}
