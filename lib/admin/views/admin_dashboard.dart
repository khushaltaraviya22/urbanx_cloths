import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_typography.dart';
import '../../data/repositories/cart_repository.dart';
import '../../routes/app_routes.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  Map<String, dynamic> stats = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      stats = await Get.find<OrderRepository>().getStats();
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Admin Panel'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 20), onPressed: () => Get.back()),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: () async {
                setState(() => loading = true);
                await _load();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Dashboard', style: AppTypography.h1),
                  const SizedBox(height: 4),
                  Text('Overview of your store', style: AppTypography.bodySmall),
                  const SizedBox(height: 20),
                  GridView.count(
                    crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.4,
                    children: [
                      _StatCard('Revenue', '₹${((stats['totalRevenue'] ?? 0) / 1000).toStringAsFixed(1)}K', Icons.trending_up, AppColors.success),
                      _StatCard('Orders', '${stats['totalOrders'] ?? 0}', Icons.receipt_long, AppColors.info),
                      _StatCard('Pending', '${stats['pendingOrders'] ?? 0}', Icons.pending_actions, AppColors.warning),
                      _StatCard('Avg Order', '₹${(stats['averageOrderValue'] ?? 0).toStringAsFixed(0)}', Icons.analytics, AppColors.accent),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text('Quick Actions', style: AppTypography.h3),
                  const SizedBox(height: 16),
                  _ActionCard(Icons.add_box_outlined, 'Add Product', 'Create new listing', () => Get.toNamed(AppRoutes.adminAddProduct)),
                  _ActionCard(Icons.inventory_2_outlined, 'Manage Products', 'Edit or delete listings', () => Get.toNamed(AppRoutes.adminManageProducts)),
                  _ActionCard(Icons.local_shipping_outlined, 'Manage Orders', 'Update order statuses', () => Get.toNamed(AppRoutes.adminOrders)),
                  _ActionCard(Icons.people_outline, 'Manage Users', 'View registered users', () => Get.toNamed(AppRoutes.adminUsers)),
                  const SizedBox(height: 40),
                ]),
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;
  const _StatCard(this.title, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: AppTypography.h3),
          Text(title, style: AppTypography.bodySmall),
        ]),
      ]),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const _ActionCard(this.icon, this.title, this.subtitle, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppTypography.labelLarge),
            Text(subtitle, style: AppTypography.bodySmall),
          ])),
          const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.mediumGrey),
        ]),
      ),
    );
  }
}
