import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/viewmodels/auth_viewmodel.dart';
import '../../../cart/viewmodels/cart_viewmodel.dart';
import '../../models/item_model.dart';
import '../../viewmodels/item_viewmodel.dart';
import 'add_edit_item_page.dart';

class ItemDetailPage extends StatefulWidget {
  final String itemId;

  const ItemDetailPage({super.key, required this.itemId});

  @override
  State<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends State<ItemDetailPage> {
  ItemModel? _item;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final item = await context.read<ItemViewModel>().getItemById(widget.itemId);
    if (!mounted) return;
    setState(() {
      _item = item;
      _loading = false;
      if (item == null) _error = 'Item not found.';
    });
    if (item != null) context.read<ItemViewModel>().recordView(item);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete listing?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final success = await context.read<ItemViewModel>().deleteItem(widget.itemId);
    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop(true);
    } else {
      final error = context.read<ItemViewModel>().submitError;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Failed to delete item'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Item Details')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _buildContent(user?.id, user?.isAdmin ?? false),
    );
  }

  Widget _buildContent(String? currentUserId, bool isAdmin) {
    final item = _item!;
    final isOwner = currentUserId != null && item.isOwnedBy(currentUserId);
    final canManage = isOwner || isAdmin;
    final inCart = context.watch<CartViewModel>().contains(item.id);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: item.imageUrl == null || item.imageUrl!.isEmpty
                ? Container(
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.image_outlined, size: 64, color: Colors.grey),
                  )
                : Image.network(
                    item.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.broken_image_outlined, size: 64, color: Colors.grey),
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(item.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    ),
                    if (!item.isAvailable)
                      const Chip(label: Text('SOLD'), backgroundColor: Colors.redAccent, labelStyle: TextStyle(color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Rs. ${item.price.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 20, color: Color(0xFF00897B), fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(label: Text(_capitalize(item.category))),
                    Chip(label: Text(_capitalize(item.condition))),
                    if (item.size != null && item.size!.isNotEmpty) Chip(label: Text('Size: ${item.size}')),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Description', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(item.description, style: const TextStyle(color: Colors.black87)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 18, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text('Sold by ${item.sellerName}', style: const TextStyle(color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 24),
                if (canManage) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit'),
                          onPressed: () async {
                            final updated = await Navigator.of(context).push<bool>(
                              MaterialPageRoute(builder: (_) => AddEditItemPage(item: item)),
                            );
                            if (updated == true) _load();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          label: const Text('Delete', style: TextStyle(color: Colors.red)),
                          style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                          onPressed: _confirmDelete,
                        ),
                      ),
                    ],
                  ),
                ] else if (item.isAvailable) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: Icon(inCart ? Icons.check : Icons.add_shopping_cart_outlined),
                      label: Text(inCart ? 'Added to Cart' : 'Add to Cart'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00897B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: inCart
                          ? null
                          : () {
                              context.read<CartViewModel>().addItem(item);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Added to cart')),
                              );
                            },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _capitalize(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
