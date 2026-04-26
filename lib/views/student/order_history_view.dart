import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/rating_dialog.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/order_model.dart';
import '../../models/pending_order_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/order_viewmodel.dart';

class OrderHistoryView extends StatelessWidget {
  const OrderHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final authVM = context.read<AuthViewModel>();
    final orderVM = context.read<OrderViewModel>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Local Pending Orders Section
          ValueListenableBuilder<Box<PendingOrder>>(
            valueListenable: Hive.box<PendingOrder>('pendingOrdersBox').listenable(),
            builder: (context, box, _) {
              if (box.isEmpty) return const SizedBox.shrink();
              
              return Column(
                children: box.values.map((order) => _PendingOrderCard(order: order)).toList(),
              );
            },
          ),
          
          // Online Orders Section
          Expanded(
            child: StreamBuilder<List<OrderModel>>(
              stream: orderVM.userOrdersStream(authVM.user?.uid ?? '', authVM.cafeteria),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final orders = snapshot.data ?? [];

                if (orders.isEmpty && Hive.box<PendingOrder>('pendingOrdersBox').isEmpty) {
                  return const Center(child: Text('You haven\'t placed any orders yet.'));
                }

                return ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return _OrderCard(order: order);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingOrderCard extends StatelessWidget {
  final PendingOrder order;
  const _PendingOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final bool hasFailed = order.syncStatus == 'failed';
    final Color cardColor = hasFailed ? Colors.red[50]! : Colors.orange[50]!;
    final Color borderColor = hasFailed ? Colors.red[300]! : Colors.orange[300]!;
    final Color iconColor = hasFailed ? Colors.red : Colors.orange;
    final IconData icon = hasFailed ? Icons.sync_problem : Icons.cloud_upload_outlined;
    final String statusText = hasFailed ? 'Sync Failed — Review Cart' : 'Waiting for Internet...';

    return Card(
      color: cardColor,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: 1),
      ),
      child: ExpansionTile(
        leading: Icon(icon, color: iconColor),
        title: Row(
          children: [
            Expanded(
              child: Text(
                'GHS ${order.totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: borderColor.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!hasFailed) ...[
                    SizedBox(
                      width: 10,
                      height: 10,
                      child: CircularProgressIndicator(strokeWidth: 2, color: iconColor),
                    ),
                    const SizedBox(width: 4),
                  ] else
                    Icon(Icons.warning_amber_rounded, size: 12, color: iconColor),
                  const SizedBox(width: 4),
                  Text(
                    statusText,
                    style: TextStyle(fontSize: 10, color: iconColor, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
        subtitle: Text(
          'Placed ${DateFormat('dd MMM, hh:mm a').format(order.createdAt)} · ${order.items.length} item(s)',
          style: const TextStyle(fontSize: 11),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                ...order.items.map((item) {
                  final name = item['name'] ?? 'Item';
                  final qty = item['quantity'] ?? 1;
                  final price = (item['price'] ?? 0.0).toDouble();
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${qty}x $name', style: const TextStyle(fontSize: 13)),
                        Text('GHS ${(qty * price).toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  );
                }),
                const Divider(),
                if (hasFailed)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.red, size: 16),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'One or more items may be out of stock. Please update your cart.',
                            style: TextStyle(fontSize: 11, color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ExpansionTile(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Order #${order.id.substring(0, 5)}', style: const TextStyle(fontWeight: FontWeight.bold)),
            _StatusBadge(status: order.status),
          ],
        ),
        subtitle: Text(DateFormat('dd MMM, hh:mm a').format(order.createdAt)),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${item.quantity}x ${item.name}'),
                          Text('GHS ${(item.price * item.quantity).toStringAsFixed(2)}'),
                        ],
                      ),
                    )),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('GHS ${order.totalPrice.toStringAsFixed(2)}', 
                        style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
                  ],
                ),
                if (order.status == 'completed') ...[
                  const SizedBox(height: 16),
                  const Text('Rate items from this order:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...order.items.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => RatingDialog(orderId: order.id, item: item),
                        );
                      },
                      icon: const Icon(Icons.star_outline, size: 16),
                      label: Text('Rate ${item.name}', style: const TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  )),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'preparing': color = Colors.orange; break;
      case 'ready': color = Colors.blue; break;
      case 'completed': color = Colors.green; break;
      default: color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
