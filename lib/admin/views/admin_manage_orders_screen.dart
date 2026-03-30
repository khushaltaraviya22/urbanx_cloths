import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_typography.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/models.dart';
import '../../data/repositories/cart_repository.dart';

class AdminManageOrdersScreen extends StatefulWidget {
  const AdminManageOrdersScreen({super.key});
  @override
  State<AdminManageOrdersScreen> createState() => _AdminManageOrdersScreenState();
}

class _AdminManageOrdersScreenState extends State<AdminManageOrdersScreen> {
  final _repo = Get.find<OrderRepository>();
  List<OrderModel> _orders = [];
  List<OrderModel> _filtered = [];
  bool _loading = true;
  String _selectedStatus = 'all';

  final _statuses = ['all', 'placed', 'confirmed', 'shipped', 'delivered', 'cancelled'];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _loading = true);
    try {
      _orders = await _repo.getAllOrders(limit: 50);
      _applyFilter();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load orders: $e', snackPosition: SnackPosition.BOTTOM);
    }
    if (mounted) setState(() => _loading = false);
  }

  void _applyFilter() {
    if (_selectedStatus == 'all') {
      _filtered = List.from(_orders);
    } else {
      _filtered = _orders.where((o) => o.orderStatus == _selectedStatus).toList();
    }
    if (mounted) setState(() {});
  }

  Future<void> _updateOrderStatus(OrderModel order, String newStatus) async {
    final noteController = TextEditingController();
    final trackingController = TextEditingController(text: order.trackingNumber ?? '');

    final confirm = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Update Status', style: AppTypography.h4),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(text: TextSpan(
                style: AppTypography.bodyMedium,
                children: [
                  const TextSpan(text: 'Change status from '),
                  TextSpan(text: order.orderStatus.capitalizeFirst!, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const TextSpan(text: ' to '),
                  TextSpan(text: newStatus.capitalizeFirst!, style: TextStyle(fontWeight: FontWeight.w700, color: _getStatusColor(newStatus))),
                ],
              )),
              const SizedBox(height: 16),
              if (newStatus == 'shipped') ...[
                TextField(
                  controller: trackingController,
                  decoration: InputDecoration(
                    labelText: 'Tracking Number',
                    hintText: 'Enter tracking number',
                    filled: true,
                    fillColor: AppColors.offWhite,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  ),
                  style: AppTypography.bodyMedium,
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: noteController,
                decoration: InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Add a note...',
                  filled: true,
                  fillColor: AppColors.offWhite,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
                style: AppTypography.bodyMedium,
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('Cancel', style: AppTypography.labelLarge.copyWith(color: AppColors.darkGrey))),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text('Update', style: AppTypography.labelLarge.copyWith(color: _getStatusColor(newStatus))),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _repo.updateStatus(
          order.id,
          status: newStatus,
          note: noteController.text.isNotEmpty ? noteController.text : null,
          tracking: newStatus == 'shipped' && trackingController.text.isNotEmpty ? trackingController.text : null,
        );
        Get.snackbar('Updated', 'Order ${order.id} → ${newStatus.capitalizeFirst}', snackPosition: SnackPosition.BOTTOM);
        await _loadOrders();
      } catch (e) {
        Get.snackbar('Error', 'Failed to update: $e', snackPosition: SnackPosition.BOTTOM);
      }
    }
  }

  void _showOrderDetail(OrderModel order) {
    Get.bottomSheet(
      _OrderDetailSheet(order: order, onUpdateStatus: _updateOrderStatus),
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'placed': return AppColors.info;
      case 'confirmed': return AppColors.accent;
      case 'shipped': return AppColors.warning;
      case 'delivered': return AppColors.success;
      case 'cancelled': return AppColors.error;
      default: return AppColors.darkGrey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'placed': return Icons.receipt_outlined;
      case 'confirmed': return Icons.check_circle_outline;
      case 'shipped': return Icons.local_shipping_outlined;
      case 'delivered': return Icons.done_all;
      case 'cancelled': return Icons.cancel_outlined;
      default: return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Manage Orders'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 20), onPressed: () => Get.back()),
      ),
      body: Column(
        children: [
          // Status filter
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _statuses.map((s) {
                  final isSelected = s == _selectedStatus;
                  final count = s == 'all' ? _orders.length : _orders.where((o) => o.orderStatus == s).length;
                  return GestureDetector(
                    onTap: () { _selectedStatus = s; _applyFilter(); },
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: isSelected ? AppColors.primary : AppColors.lightGrey),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            s == 'all' ? 'All' : s.capitalizeFirst!,
                            style: AppTypography.labelMedium.copyWith(
                              color: isSelected ? AppColors.white : AppColors.darkGrey,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            ),
                          ),
                          if (count > 0) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.white.withValues(alpha: 0.2) : AppColors.lightGrey,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text('$count', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: isSelected ? AppColors.white : AppColors.darkGrey)),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Orders count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(children: [
              Text('${_filtered.length} orders', style: AppTypography.bodySmall),
            ]),
          ),

          // Orders list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _filtered.isEmpty
                    ? EmptyState(icon: Icons.receipt_long_outlined, title: 'No Orders', subtitle: 'No orders found for this filter')
                    : RefreshIndicator(
                        onRefresh: _loadOrders,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) => _OrderCard(
                            order: _filtered[i],
                            statusColor: _getStatusColor(_filtered[i].orderStatus),
                            statusIcon: _getStatusIcon(_filtered[i].orderStatus),
                            onTap: () => _showOrderDetail(_filtered[i]),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final Color statusColor;
  final IconData statusIcon;
  final VoidCallback onTap;
  const _OrderCard({required this.order, required this.statusColor, required this.statusIcon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(order.createdAt);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order ID & Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(order.id, style: AppTypography.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(order.orderStatus.capitalizeFirst!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: statusColor)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Items preview
            Row(
              children: [
                // Item thumbnails
                SizedBox(
                  height: 40,
                  child: Row(
                    children: order.items.take(3).map((item) => Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: item.thumbnailUrl.isNotEmpty
                            ? AppCachedImage(imageUrl: item.thumbnailUrl, width: 40, height: 40)
                            : Container(width: 40, height: 40, color: AppColors.lightGrey, child: const Icon(Icons.image, size: 16, color: AppColors.mediumGrey)),
                      ),
                    )).toList(),
                  ),
                ),
                if (order.items.length > 3)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text('+${order.items.length - 3}', style: AppTypography.labelMedium),
                  ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('₹${order.totalAmount.toStringAsFixed(0)}', style: AppTypography.labelLarge),
                    Text('${order.totalItems} items', style: AppTypography.bodySmall),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Date & Payment
            Row(
              children: [
                Icon(Icons.access_time, size: 13, color: AppColors.mediumGrey),
                const SizedBox(width: 4),
                Text(dateStr, style: AppTypography.bodySmall),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: order.paymentStatus == 'completed' ? AppColors.success.withValues(alpha: 0.1) : AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    order.paymentMethod.toUpperCase(),
                    style: AppTypography.labelSmall.copyWith(
                      color: order.paymentStatus == 'completed' ? AppColors.success : AppColors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderDetailSheet extends StatelessWidget {
  final OrderModel order;
  final Future<void> Function(OrderModel, String) onUpdateStatus;
  const _OrderDetailSheet({required this.order, required this.onUpdateStatus});

  List<String> get _nextStatuses {
    switch (order.orderStatus) {
      case 'placed': return ['confirmed', 'cancelled'];
      case 'confirmed': return ['shipped', 'cancelled'];
      case 'shipped': return ['delivered'];
      case 'delivered': return [];
      case 'cancelled': return [];
      default: return [];
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'placed': return AppColors.info;
      case 'confirmed': return AppColors.accent;
      case 'shipped': return AppColors.warning;
      case 'delivered': return AppColors.success;
      case 'cancelled': return AppColors.error;
      default: return AppColors.darkGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(order.createdAt);
    final address = order.shippingAddress;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (_, scrollCtrl) => SingleChildScrollView(
        controller: scrollCtrl,
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Handle
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.lightGrey, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),

          // Header
          Text('Order Details', style: AppTypography.h3),
          const SizedBox(height: 4),
          Text(order.id, style: AppTypography.bodySmall),
          const SizedBox(height: 4),
          Text(dateStr, style: AppTypography.bodySmall),
          const SizedBox(height: 20),

          // Status actions
          if (_nextStatuses.isNotEmpty) ...[
            Text('UPDATE STATUS', style: AppTypography.sectionHeader),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _nextStatuses.map((s) {
                final color = _getStatusColor(s);
                return GestureDetector(
                  onTap: () {
                    Get.back();
                    onUpdateStatus(order, s);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: color.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(s == 'cancelled' ? Icons.cancel_outlined : Icons.arrow_forward, size: 16, color: color),
                        const SizedBox(width: 6),
                        Text('Mark as ${s.capitalizeFirst}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],

          // Items
          Text('ITEMS (${order.totalItems})', style: AppTypography.sectionHeader),
          const SizedBox(height: 10),
          ...order.items.map((item) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.offWhite, borderRadius: BorderRadius.circular(10)),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: item.thumbnailUrl.isNotEmpty
                      ? AppCachedImage(imageUrl: item.thumbnailUrl, width: 50, height: 50)
                      : Container(width: 50, height: 50, color: AppColors.lightGrey),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.productName, style: AppTypography.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('${item.size} • ${item.color} • Qty: ${item.quantity}', style: AppTypography.bodySmall),
                  ]),
                ),
                Text('₹${item.subtotal.toStringAsFixed(0)}', style: AppTypography.labelLarge),
              ],
            ),
          )),
          const SizedBox(height: 16),

          // Price breakdown
          Text('PAYMENT SUMMARY', style: AppTypography.sectionHeader),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.offWhite, borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              _SummaryRow('Subtotal', '₹${order.subtotal.toStringAsFixed(0)}'),
              if (order.discount > 0) _SummaryRow('Discount', '-₹${order.discount.toStringAsFixed(0)}', color: AppColors.success),
              _SummaryRow('Shipping', order.shippingCharge > 0 ? '₹${order.shippingCharge.toStringAsFixed(0)}' : 'Free'),
              if (order.tax > 0) _SummaryRow('Tax', '₹${order.tax.toStringAsFixed(0)}'),
              const Divider(height: 16),
              _SummaryRow('Total', '₹${order.totalAmount.toStringAsFixed(0)}', isBold: true),
              const SizedBox(height: 6),
              _SummaryRow('Payment', '${order.paymentMethod.toUpperCase()} - ${order.paymentStatus.capitalizeFirst}'),
            ]),
          ),
          const SizedBox(height: 16),

          // Shipping address
          if (address.isNotEmpty) ...[
            Text('SHIPPING ADDRESS', style: AppTypography.sectionHeader),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.offWhite, borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (address['label'] != null) Text(address['label'], style: AppTypography.labelLarge),
                const SizedBox(height: 4),
                Text('${address['street'] ?? ''}\n${address['city'] ?? ''}, ${address['state'] ?? ''} - ${address['pincode'] ?? ''}', style: AppTypography.bodyMedium),
              ]),
            ),
          ],

          // Tracking
          if (order.trackingNumber != null && order.trackingNumber!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('TRACKING', style: AppTypography.sectionHeader),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.offWhite, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                const Icon(Icons.local_shipping_outlined, size: 20, color: AppColors.darkGrey),
                const SizedBox(width: 10),
                Text(order.trackingNumber!, style: AppTypography.labelLarge),
              ]),
            ),
          ],

          // Status history
          if (order.statusHistory.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('STATUS HISTORY', style: AppTypography.sectionHeader),
            const SizedBox(height: 10),
            ...order.statusHistory.reversed.map((h) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(color: _getStatusColor(h.status), shape: BoxShape.circle),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(h.status.capitalizeFirst!, style: AppTypography.labelLarge),
                    Text(DateFormat('dd MMM yyyy, hh:mm a').format(h.timestamp), style: AppTypography.bodySmall),
                    if (h.note != null && h.note!.isNotEmpty) Text(h.note!, style: AppTypography.bodySmall.copyWith(fontStyle: FontStyle.italic)),
                  ]),
                ),
              ]),
            )),
          ],

          const SizedBox(height: 40),
        ]),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label, value;
  final bool isBold;
  final Color? color;
  const _SummaryRow(this.label, this.value, {this.isBold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: isBold ? AppTypography.labelLarge : AppTypography.bodyMedium),
          Text(value, style: isBold
              ? AppTypography.labelLarge
              : AppTypography.bodyMedium.copyWith(color: color ?? AppColors.charcoal)),
        ],
      ),
    );
  }
}
