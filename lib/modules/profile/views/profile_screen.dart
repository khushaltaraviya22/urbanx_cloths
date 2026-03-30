import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/theme/app_colors.dart';
import '../../../config/theme/app_typography.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/providers/auth_controller.dart';
import '../../../routes/app_routes.dart';

class ProfileScreen extends GetView<AuthController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(title: const Text('Profile')),
      body: Obx(() {
        final u = controller.user.value;
        if (u == null) {
          return EmptyState(
            icon: Icons.person_outline,
            title: 'Not logged in',
            actionText: 'Sign In',
            onAction: () => Get.offAllNamed(AppRoutes.login),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            // Avatar card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20)),
              child: Row(children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.primary,
                  backgroundImage:
                      u.photoUrl != null ? NetworkImage(u.photoUrl!) : null,
                  child: u.photoUrl == null
                      ? Text(
                          u.displayName.isNotEmpty
                              ? u.displayName[0].toUpperCase()
                              : '?',
                          style:
                              AppTypography.h2.copyWith(color: AppColors.white))
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(u.displayName, style: AppTypography.h4),
                      const SizedBox(height: 2),
                      Text(u.email, style: AppTypography.bodySmall),
                      if (u.phone != null && u.phone!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(u.phone!, style: AppTypography.bodySmall),
                      ],
                      if (u.isAdmin)
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6)),
                          child: Text('ADMIN',
                              style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.accentDark,
                                  fontWeight: FontWeight.w700)),
                        ),
                    ])),
                IconButton(
                  onPressed: () => Get.toNamed(AppRoutes.editProfile),
                  icon: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.edit_outlined,
                        size: 18, color: AppColors.primary),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 20),

            // Menu
            Container(
              decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20)),
              child: Column(children: [
                _MenuItem(Icons.receipt_long_outlined, 'My Orders',
                    () => Get.toNamed(AppRoutes.orders)),
                _MenuItem(Icons.favorite_outline, 'Wishlist', () {
                  // Navigate to main screen wishlist tab
                  Get.until((route) => route.settings.name == AppRoutes.main);
                }),
                _MenuItem(Icons.location_on_outlined, 'Saved Addresses',
                    () => _showAddresses(context)),
                _MenuItem(Icons.notifications_outlined, 'Notifications',
                    () => Get.toNamed(AppRoutes.notifications)),
                if (u.isAdmin)
                  _MenuItem(Icons.admin_panel_settings_outlined, 'Admin Panel',
                      () => Get.toNamed(AppRoutes.adminDashboard),
                      accent: AppColors.accent),
              ]),
            ),
            const SizedBox(height: 20),

            Container(
              decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20)),
              child: Column(children: [
                _MenuItem(Icons.help_outline, 'Help & Support',
                    () => _showHelp(context)),
                _MenuItem(Icons.info_outline, 'About UrbanX',
                    () => _showAbout(context)),
                _MenuItem(Icons.share_outlined, 'Share App', () {
                  Get.snackbar('Share', 'Share link copied!',
                      snackPosition: SnackPosition.BOTTOM);
                }),
              ]),
            ),
            const SizedBox(height: 20),

            // Logout
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmLogout(context),
                icon:
                    const Icon(Icons.logout, size: 18, color: AppColors.error),
                label: Text('Sign Out',
                    style:
                        AppTypography.button.copyWith(color: AppColors.error)),
                style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
            const SizedBox(height: 16),
            Text('UrbanX v1.0.0', style: AppTypography.labelSmall),
            const SizedBox(height: 40),
          ]),
        );
      }),
    );
  }

  void _confirmLogout(BuildContext context) {
    Get.defaultDialog(
      title: 'Sign Out',
      titleStyle: AppTypography.h4,
      middleText: 'Are you sure you want to sign out?',
      textConfirm: 'Sign Out',
      textCancel: 'Cancel',
      confirmTextColor: AppColors.white,
      buttonColor: AppColors.error,
      onConfirm: () {
        Get.back();
        controller.signOut();
      },
    );
  }

  void _showAddresses(BuildContext context) {
    final u = controller.user.value;
    if (u == null) return;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Saved Addresses', style: AppTypography.h3),
              const SizedBox(height: 16),
              if (u.addresses.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                      child: Column(children: [
                    const Icon(Icons.location_off_outlined,
                        size: 48, color: AppColors.mediumGrey),
                    const SizedBox(height: 12),
                    Text('No saved addresses',
                        style: AppTypography.bodyMedium
                            .copyWith(color: AppColors.darkGrey)),
                    const SizedBox(height: 4),
                    Text('Add an address during checkout',
                        style: AppTypography.bodySmall),
                  ])),
                )
              else
                ...u.addresses.map((a) => Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                          color: AppColors.offWhite,
                          borderRadius: BorderRadius.circular(12)),
                      child: Row(children: [
                        const Icon(Icons.location_on_outlined,
                            color: AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(a.label, style: AppTypography.labelLarge),
                              Text(a.fullAddress,
                                  style: AppTypography.bodySmall),
                            ])),
                        if (a.isDefault)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4)),
                            child: Text('Default',
                                style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w700)),
                          ),
                      ]),
                    )),
              const SizedBox(height: 16),
            ]),
      ),
    );
  }

  void _showHelp(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Help & Support', style: AppTypography.h3),
              const SizedBox(height: 16),
              _HelpItem(Icons.email_outlined, 'Email Us', 'support@urbanx.com'),
              _HelpItem(Icons.phone_outlined, 'Call Us', '+91 98765 43210'),
              _HelpItem(
                  Icons.chat_outlined, 'Live Chat', 'Available 9 AM - 9 PM'),
              _HelpItem(Icons.description_outlined, 'FAQs',
                  'Frequently asked questions'),
              const SizedBox(height: 16),
            ]),
      ),
    );
  }

  void _showAbout(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16)),
            child: Center(
                child: Text('UX',
                    style: AppTypography.h3.copyWith(color: AppColors.white))),
          ),
          const SizedBox(height: 16),
          Text('UrbanX', style: AppTypography.h2),
          const SizedBox(height: 4),
          Text('Premium Fashion Store', style: AppTypography.bodySmall),
          const SizedBox(height: 16),
          Text(
              'UrbanX brings you the finest collection of clothing from premium brands. Discover your style with our curated selection of men\'s, women\'s, and kids\' fashion.',
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text('Version 1.0.0', style: AppTypography.labelSmall),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? accent;

  const _MenuItem(this.icon, this.title, this.onTap, {this.accent});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: (accent ?? AppColors.primary).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 20, color: accent ?? AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
              child: Text(title,
                  style: AppTypography.bodyMedium
                      .copyWith(fontWeight: FontWeight.w500))),
          const Icon(Icons.arrow_forward_ios,
              size: 14, color: AppColors.mediumGrey),
        ]),
      ),
    );
  }
}

class _HelpItem extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;

  const _HelpItem(this.icon, this.title, this.subtitle);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 14),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AppTypography.labelLarge),
          Text(subtitle, style: AppTypography.bodySmall),
        ]),
      ]),
    );
  }
}
