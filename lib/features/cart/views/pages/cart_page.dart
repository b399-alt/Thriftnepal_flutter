import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../order/viewmodels/order_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<void> _checkout(BuildContext context) async {
    final cart = context.read<CartViewModel>();
    final orderViewModel = context.read<OrderViewModel>();
    final itemIds = cart.items.map((i) => i.id).toList();
    if (itemIds.isEmpty) return;

    final failures = await orderViewModel.checkout(itemIds);
    if (!context.mounted) return;

    // Remove everything that succeeded; keep failed items in the cart.
    for (final id in itemIds) {
      if (!failures.containsKey(id)) {
        cart.removeItem(id);
      }
    }

    if (failures.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order placed!'), backgroundColor: Color(0xFF00897B)),
      );
      Navigator.of(context).pushNamed('/orders');
    } else {
      final failedTitles = cart.items.where((i) => failures.containsKey(i.id)).map((i) => i.title).join(', ');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            itemIds.length == failures.length
                ? 'Checkout failed: ${failures.values.first}'
                : 'Some items could not be ordered: $failedTitles',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartViewModel>();
    final orderViewModel = context.watch<OrderViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: cart.items.isEmpty
          ? const Center(child: Text('Your cart is empty.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: cart.items.length,
              itemBuilder: (context, index) {
                final item = cart.items[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: SizedBox(
                      width: 56,
                      height: 56,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: item.imageUrl == null || item.imageUrl!.isEmpty
                            ? Container(
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.image_outlined, color: Colors.grey),
                              )
                            : Image.network(
                                item.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stack) => Container(
                                  color: Colors.grey.shade200,
                                  child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
                                ),
                              ),
                      ),
                    ),
                    title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('Rs. ${item.price.toStringAsFixed(0)}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                      onPressed: () => cart.removeItem(item.id),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: cart.items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        Text(
                          'Rs. ${cart.total.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00897B)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: orderViewModel.isCheckingOut ? null : () => _checkout(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00897B),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: orderViewModel.isCheckingOut
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('Checkout'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
