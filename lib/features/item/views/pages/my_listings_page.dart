import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/item_model.dart';
import '../../viewmodels/item_viewmodel.dart';
import 'add_edit_item_page.dart';
import 'item_detail_page.dart';

class MyListingsPage extends StatefulWidget {
  const MyListingsPage({super.key});

  @override
  State<MyListingsPage> createState() => _MyListingsPageState();
}

class _MyListingsPageState extends State<MyListingsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ItemViewModel>().loadMyItems();
    });
  }

  Future<void> _confirmDelete(ItemModel item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete listing?'),
        content: Text('Remove "${item.title}" permanently?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final viewModel = context.read<ItemViewModel>();
    final success = await viewModel.deleteItem(item.id);
    if (!mounted) return;
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.submitError ?? 'Failed to delete item'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ItemViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Listings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final created = await Navigator.of(context).push<bool>(
                MaterialPageRoute(builder: (_) => const AddEditItemPage()),
              );
              if (created == true && context.mounted) {
                context.read<ItemViewModel>().loadMyItems();
              }
            },
          ),
        ],
      ),
      body: _buildBody(viewModel),
    );
  }

  Widget _buildBody(ItemViewModel viewModel) {
    if (viewModel.isMyItemsLoading && viewModel.myItems.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.myItemsStatus == ItemLoadStatus.error && viewModel.myItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(viewModel.myItemsError ?? 'Something went wrong'),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: viewModel.loadMyItems, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (viewModel.myItems.isEmpty) {
      return const Center(child: Text("You haven't listed anything yet."));
    }

    return RefreshIndicator(
      onRefresh: viewModel.loadMyItems,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: viewModel.myItems.length,
        itemBuilder: (context, index) {
          final item = viewModel.myItems[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ItemDetailPage(itemId: item.id)),
                );
                if (context.mounted) viewModel.loadMyItems();
              },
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
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Chip(
                    label: Text(item.isAvailable ? 'Available' : 'Sold'),
                    backgroundColor: item.isAvailable ? const Color(0xFFE0F2F1) : Colors.grey.shade300,
                    labelStyle: TextStyle(
                      fontSize: 11,
                      color: item.isAvailable ? const Color(0xFF00897B) : Colors.black54,
                    ),
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () async {
                      final updated = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(builder: (_) => AddEditItemPage(item: item)),
                      );
                      if (updated == true && context.mounted) viewModel.loadMyItems();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                    onPressed: () => _confirmDelete(item),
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
