import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_typography.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/services/firebase_service.dart';
import '../../data/models/models.dart';
import '../../data/repositories/cart_repository.dart';

class AdminManageUsersScreen extends StatefulWidget {
  const AdminManageUsersScreen({super.key});
  @override
  State<AdminManageUsersScreen> createState() => _AdminManageUsersScreenState();
}

class _AdminManageUsersScreenState extends State<AdminManageUsersScreen> {
  final _fb = Get.find<FirebaseService>();
  final _orderRepo = Get.find<OrderRepository>();
  List<UserModel> _users = [];
  List<UserModel> _filtered = [];
  bool _loading = true;
  String _searchQuery = '';
  String _selectedFilter = 'all';
  final _searchController = TextEditingController();

  // Cache order counts per user
  final Map<String, int> _orderCounts = {};

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() => _loading = true);
    try {
      final snap = await _fb.usersRef.orderBy('createdAt', descending: true).limit(100).get();
      _users = snap.docs.map((d) => UserModel.fromFirestore(d)).toList();

      // Load order counts for each user
      _orderCounts.clear();
      for (final user in _users) {
        try {
          final orders = await _orderRepo.getUserOrders(user.uid, limit: 100);
          _orderCounts[user.uid] = orders.length;
        } catch (_) {
          _orderCounts[user.uid] = 0;
        }
      }

      _applyFilters();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load users: $e', snackPosition: SnackPosition.BOTTOM);
    }
    if (mounted) setState(() => _loading = false);
  }

  void _applyFilters() {
    _filtered = List.from(_users);

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      _filtered = _filtered.where((u) =>
        u.displayName.toLowerCase().contains(q) ||
        u.email.toLowerCase().contains(q) ||
        (u.phone ?? '').contains(q)
      ).toList();
    }

    if (_selectedFilter == 'admin') {
      _filtered = _filtered.where((u) => u.isAdmin).toList();
    } else if (_selectedFilter == 'user') {
      _filtered = _filtered.where((u) => !u.isAdmin).toList();
    }

    if (mounted) setState(() {});
  }

  Future<void> _toggleRole(UserModel user) async {
    final newRole = user.isAdmin ? 'user' : 'admin';
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Change Role', style: AppTypography.h4),
        content: RichText(text: TextSpan(
          style: AppTypography.bodyMedium,
          children: [
            const TextSpan(text: 'Change '),
            TextSpan(text: user.displayName, style: const TextStyle(fontWeight: FontWeight.w700)),
            const TextSpan(text: ' from '),
            TextSpan(text: user.role.capitalizeFirst!, style: const TextStyle(fontWeight: FontWeight.w700)),
            const TextSpan(text: ' to '),
            TextSpan(text: newRole.capitalizeFirst!, style: TextStyle(fontWeight: FontWeight.w700, color: newRole == 'admin' ? AppColors.warning : AppColors.info)),
            const TextSpan(text: '?'),
          ],
        )),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('Cancel', style: AppTypography.labelLarge.copyWith(color: AppColors.darkGrey))),
          TextButton(onPressed: () => Get.back(result: true), child: Text('Confirm', style: AppTypography.labelLarge.copyWith(color: AppColors.primary))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _fb.usersRef.doc(user.uid).update({
          'role': newRole,
          'updatedAt': Timestamp.fromDate(DateTime.now()),
        });
        Get.snackbar('Updated', '${user.displayName} is now ${newRole.capitalizeFirst}', snackPosition: SnackPosition.BOTTOM);
        await _loadUsers();
      } catch (e) {
        Get.snackbar('Error', 'Failed to update role: $e', snackPosition: SnackPosition.BOTTOM);
      }
    }
  }

  void _showUserDetail(UserModel user) {
    Get.bottomSheet(
      _UserDetailSheet(user: user, orderCount: _orderCounts[user.uid] ?? 0, onToggleRole: () => _toggleRole(user)),
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Manage Users'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 20), onPressed: () => Get.back()),
      ),
      body: Column(
        children: [
          // Search & Filter
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (v) {
                    _searchQuery = v;
                    _applyFilters();
                  },
                  style: AppTypography.bodyMedium,
                  decoration: InputDecoration(
                    hintText: 'Search by name, email, or phone...',
                    hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.mediumGrey),
                    prefixIcon: const Icon(Icons.search, color: AppColors.mediumGrey, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18, color: AppColors.mediumGrey),
                            onPressed: () {
                              _searchController.clear();
                              _searchQuery = '';
                              _applyFilters();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.offWhite,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildFilterChip('All', 'all'),
                      _buildFilterChip('Users', 'user'),
                      _buildFilterChip('Admins', 'admin'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(children: [
              Text('${_filtered.length} users', style: AppTypography.bodySmall),
            ]),
          ),

          // User list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _filtered.isEmpty
                    ? EmptyState(icon: Icons.people_outline, title: 'No Users Found', subtitle: _searchQuery.isNotEmpty ? 'Try a different search term' : 'No registered users yet')
                    : RefreshIndicator(
                        onRefresh: _loadUsers,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) => _UserCard(
                            user: _filtered[i],
                            orderCount: _orderCounts[_filtered[i].uid] ?? 0,
                            onTap: () => _showUserDetail(_filtered[i]),
                            onToggleRole: () => _toggleRole(_filtered[i]),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = value == _selectedFilter;
    return GestureDetector(
      onTap: () { _selectedFilter = value; _applyFilters(); },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.lightGrey),
        ),
        child: Text(label, style: AppTypography.labelMedium.copyWith(
          color: isSelected ? AppColors.white : AppColors.darkGrey,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        )),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final UserModel user;
  final int orderCount;
  final VoidCallback onTap, onToggleRole;
  const _UserCard({required this.user, required this.orderCount, required this.onTap, required this.onToggleRole});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMM yyyy').format(user.createdAt);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 50, height: 50,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: user.photoUrl != null && user.photoUrl!.isNotEmpty
                  ? ClipOval(child: AppCachedImage(imageUrl: user.photoUrl!, width: 50, height: 50))
                  : Center(child: Text(
                      user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : '?',
                      style: AppTypography.h3.copyWith(color: AppColors.primary),
                    )),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(user.displayName, style: AppTypography.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: user.isAdmin ? AppColors.warning.withValues(alpha: 0.1) : AppColors.info.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          user.role.capitalizeFirst!,
                          style: AppTypography.labelSmall.copyWith(
                            color: user.isAdmin ? AppColors.warning : AppColors.info,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(user.email, style: AppTypography.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.shopping_bag_outlined, size: 13, color: AppColors.mediumGrey),
                      const SizedBox(width: 3),
                      Text('$orderCount orders', style: AppTypography.bodySmall),
                      const SizedBox(width: 12),
                      Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.mediumGrey),
                      const SizedBox(width: 3),
                      Text('Joined $dateStr', style: AppTypography.bodySmall),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.mediumGrey),
          ],
        ),
      ),
    );
  }
}

class _UserDetailSheet extends StatelessWidget {
  final UserModel user;
  final int orderCount;
  final VoidCallback onToggleRole;
  const _UserDetailSheet({required this.user, required this.orderCount, required this.onToggleRole});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(user.createdAt);

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (_, scrollCtrl) => SingleChildScrollView(
        controller: scrollCtrl,
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Handle
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.lightGrey, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 24),

          // Avatar + Name
          Center(
            child: Column(children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: user.photoUrl != null && user.photoUrl!.isNotEmpty
                    ? ClipOval(child: AppCachedImage(imageUrl: user.photoUrl!, width: 80, height: 80))
                    : Center(child: Text(
                        user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : '?',
                        style: AppTypography.h1.copyWith(color: AppColors.primary),
                      )),
              ),
              const SizedBox(height: 12),
              Text(user.displayName, style: AppTypography.h3),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: user.isAdmin ? AppColors.warning.withValues(alpha: 0.1) : AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  user.role.capitalizeFirst!,
                  style: AppTypography.labelMedium.copyWith(
                    color: user.isAdmin ? AppColors.warning : AppColors.info,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 24),

          // Details
          Text('USER DETAILS', style: AppTypography.sectionHeader),
          const SizedBox(height: 12),
          _DetailRow(Icons.email_outlined, 'Email', user.email),
          if (user.phone != null && user.phone!.isNotEmpty)
            _DetailRow(Icons.phone_outlined, 'Phone', user.phone!),
          _DetailRow(Icons.calendar_today_outlined, 'Joined', dateStr),
          _DetailRow(Icons.shopping_bag_outlined, 'Total Orders', '$orderCount'),
          const SizedBox(height: 20),

          // Addresses
          if (user.addresses.isNotEmpty) ...[
            Text('ADDRESSES (${user.addresses.length})', style: AppTypography.sectionHeader),
            const SizedBox(height: 10),
            ...user.addresses.map((addr) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.offWhite, borderRadius: BorderRadius.circular(10)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(addr.label, style: AppTypography.labelLarge),
                  if (addr.isDefault) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                      child: Text('Default', style: AppTypography.labelSmall.copyWith(color: AppColors.success, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ]),
                const SizedBox(height: 4),
                Text(addr.fullAddress, style: AppTypography.bodySmall),
              ]),
            )),
            const SizedBox(height: 16),
          ],

          // Role toggle action
          Text('ACTIONS', style: AppTypography.sectionHeader),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              Get.back();
              onToggleRole();
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: user.isAdmin ? AppColors.info.withValues(alpha: 0.08) : AppColors.warning.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: user.isAdmin ? AppColors.info.withValues(alpha: 0.2) : AppColors.warning.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Icon(
                    user.isAdmin ? Icons.person_outline : Icons.admin_panel_settings_outlined,
                    color: user.isAdmin ? AppColors.info : AppColors.warning,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        user.isAdmin ? 'Demote to User' : 'Promote to Admin',
                        style: AppTypography.labelLarge.copyWith(color: user.isAdmin ? AppColors.info : AppColors.warning),
                      ),
                      Text(
                        user.isAdmin ? 'Remove admin privileges' : 'Grant admin access',
                        style: AppTypography.bodySmall,
                      ),
                    ]),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.mediumGrey),
                ],
              ),
            ),
          ),

          const SizedBox(height: 40),
        ]),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _DetailRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: AppColors.offWhite, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 18, color: AppColors.darkGrey),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: AppTypography.bodySmall),
            Text(value, style: AppTypography.labelLarge),
          ]),
        ],
      ),
    );
  }
}
