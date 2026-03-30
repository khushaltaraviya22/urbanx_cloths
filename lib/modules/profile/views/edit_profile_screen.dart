import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/providers/auth_controller.dart';

class EditProfileScreen extends GetView<AuthController> {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final u = controller.user.value;
    if (u == null) return const Scaffold(body: Center(child: Text('Not logged in')));

    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: u.displayName);
    final phoneCtrl = TextEditingController(text: u.phone ?? '');
    final saving = false.obs;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 20), onPressed: () => Get.back()),
      ),
      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Avatar
            Center(
              child: Column(children: [
                CircleAvatar(
                  radius: 50, backgroundColor: AppColors.primary,
                  backgroundImage: u.photoUrl != null ? NetworkImage(u.photoUrl!) : null,
                  child: u.photoUrl == null
                      ? Text(u.displayName.isNotEmpty ? u.displayName[0].toUpperCase() : '?', style: AppTypography.h1.copyWith(color: AppColors.white))
                      : null,
                ),
                const SizedBox(height: 12),
                Text(u.email, style: AppTypography.bodySmall),
              ]),
            ),
            const SizedBox(height: 32),

            Text('PERSONAL INFORMATION', style: AppTypography.sectionHeader),
            const SizedBox(height: 16),
            AppTextField(
              controller: nameCtrl, label: 'Full Name', prefixIcon: Icons.person_outline,
              validator: (v) => v == null || v.isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: phoneCtrl, label: 'Phone Number', prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (v) {
                if (v != null && v.isNotEmpty && v.length < 10) return 'Enter valid phone number';
                return null;
              },
            ),
            const SizedBox(height: 32),

            Obx(() => AppButton(
              text: 'Save Changes',
              isLoading: saving.value,
              width: double.infinity,
              icon: Icons.check,
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                saving.value = true;
                try {
                  await controller.updateProfile({
                    'displayName': nameCtrl.text.trim(),
                    'phone': phoneCtrl.text.trim(),
                  });
                  Get.back();
                } finally {
                  saving.value = false;
                }
              },
            )),
            const SizedBox(height: 24),

            // Change password
            Center(
              child: TextButton(
                onPressed: () {
                  controller.resetPassword(u.email);
                },
                child: Text('Change Password', style: AppTypography.labelLarge.copyWith(color: AppColors.accent)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
