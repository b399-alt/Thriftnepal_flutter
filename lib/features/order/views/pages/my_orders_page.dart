import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../viewmodels/order_viewmodel.dart';

class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderViewModel>().loadMyOrders();
    });
  }

  Future<void> _confirmCancel(OrderModel order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel order?'),
        content: Text('Cancel your order for "${order.item?.title ?? 'this item'}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Yes, cancel')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final viewModel = context.read<OrderViewModel>();
    final success = await viewModel.cancelOrder(order.id);
    if (!mounted) return;
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.errorMessage ?? 'Failed to cancel order'), backgroundColor: Colors.red),
      );
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'cancelled':
        return Colors.red;
      case 'confirmed':
        return const Color(0xFF00897B);
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<OrderViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: _buildBody(viewModel),
    );
  }

  Widget _buildBody(OrderViewModel viewModel) {
    if (viewModel.isLoading && viewModel.orders.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.status == OrderLoadStatus.error && viewModel.orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(viewModel.errorMessage ?? 'Something went wrong'),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: viewModel.loadMyOrders, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (viewModel.orders.isEmpty) {
      return const Center(child: Text('No orders yet.'));
    }

    return RefreshIndicator(
      onRefresh: viewModel.loadMyOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: viewModel.orders.length,
        itemBuilder: (context, index) {
          final order = viewModel.orders[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: SizedBox(
                width: 56,
                height: 56,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: order.item?.imageUrl == null || order.item!.imageUrl!.isEmpty
                      ? Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image_outlined, color: Colors.grey),
                        )
                      : Image.network(
                          order.item!.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) => Container(
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
                          ),
                        ),
                ),
              ),
              title: Text(order.item?.title ?? 'Item unavailable', maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('Paid Rs. ${order.priceAtPurchase.toStringAsFixed(0)}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Chip(
                    label: Text(order.status.toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.white)),
                    backgroundColor: _statusColor(order.status),
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  if (!order.isCancelled)
                    IconButton(
                      icon: const Icon(Icons.close, size: 20, color: Colors.red),
                      tooltip: 'Cancel order',
                      onPressed: () => _confirmCancel(order),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
