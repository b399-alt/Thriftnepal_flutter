import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../cart/viewmodels/cart_viewmodel.dart';
import '../../../preferences/viewmodels/preferences_viewmodel.dart';
import '../../models/item_model.dart';
import '../../models/item_sort_option.dart';
import '../../viewmodels/item_viewmodel.dart';
import '../widgets/item_card.dart';
import 'item_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prefs = context.read<PreferencesViewModel>();
      final itemViewModel = context.read<ItemViewModel>();
      itemViewModel.restorePreferences(category: prefs.categoryFilter, sort: prefs.sortOption);
      itemViewModel.loadItemsWithCache();
      itemViewModel.loadRecentlyViewed();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectCategory(String? category) {
    context.read<ItemViewModel>().setCategoryFilter(category);
    context.read<PreferencesViewModel>().setCategoryFilter(category);
  }

  void _selectSort(ItemSortOption option) {
    context.read<ItemViewModel>().setSortOption(option);
    context.read<PreferencesViewModel>().setSortOption(option);
  }

  @override
  Widget build(BuildContext context) {
    final itemViewModel = context.watch<ItemViewModel>();
    final cartCount = context.watch<CartViewModel>().items.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thrift Nepal'),
        actions: [
          PopupMenuButton<ItemSortOption>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
            initialValue: itemViewModel.sortOption,
            onSelected: _selectSort,
            itemBuilder: (context) => ItemSortOption.values
                .map((option) => PopupMenuItem(value: option, child: Text(option.label)))
                .toList(),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_bag_outlined),
                onPressed: () => Navigator.of(context).pushNamed('/cart'),
              ),
              if (cartCount > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '$cartCount',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (itemViewModel.isOffline)
            Container(
              width: double.infinity,
              color: Colors.amber.shade100,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.cloud_off, size: 16, color: Colors.amber.shade900),
                  const SizedBox(width: 8),
                  Text(
                    "You're offline — showing saved items",
                    style: TextStyle(fontSize: 12, color: Colors.amber.shade900),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search items...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context.read<ItemViewModel>().setSearchQuery('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onSubmitted: (value) => context.read<ItemViewModel>().setSearchQuery(value.trim()),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _CategoryChip(
                  label: 'All',
                  selected: itemViewModel.categoryFilter == null,
                  onSelected: () => _selectCategory(null),
                ),
                ...kItemCategories.map((c) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _CategoryChip(
                        label: _capitalize(c),
                        selected: itemViewModel.categoryFilter == c,
                        onSelected: () => _selectCategory(c),
                      ),
                    )),
              ],
            ),
          ),
          if (itemViewModel.recentlyViewed.isNotEmpty) _buildRecentlyViewed(itemViewModel),
          const SizedBox(height: 8),
          Expanded(child: _buildBody(itemViewModel)),
        ],
      ),
    );
  }

  Widget _buildRecentlyViewed(ItemViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Recently Viewed', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: viewModel.recentlyViewed.length,
              itemBuilder: (context, index) {
                final item = viewModel.recentlyViewed[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ItemDetailPage(itemId: item.id)),
                    ),
                    child: SizedBox(
                      width: 70,
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 60,
                              height: 60,
                              child: item.imageUrl == null || item.imageUrl!.isEmpty
                                  ? Container(color: Colors.grey.shade200, child: const Icon(Icons.image_outlined, size: 20, color: Colors.grey))
                                  : Image.network(
                                      item.imageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stack) =>
                                          Container(color: Colors.grey.shade200, child: const Icon(Icons.broken_image_outlined, size: 20, color: Colors.grey)),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ItemViewModel viewModel) {
    if (viewModel.isLoading && viewModel.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.status == ItemLoadStatus.error && viewModel.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 8),
            Text(viewModel.errorMessage ?? 'Something went wrong'),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: viewModel.loadItems, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (viewModel.items.isEmpty) {
      return const Center(child: Text('No items found.'));
    }

    return RefreshIndicator(
      onRefresh: viewModel.loadItems,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: viewModel.items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.7,
        ),
        itemBuilder: (context, index) {
          final item = viewModel.items[index];
          return ItemCard(
            item: item,
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ItemDetailPage(itemId: item.id)),
              );
              if (context.mounted) viewModel.loadItems();
            },
          );
        },
      ),
    );
  }

  String _capitalize(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _CategoryChip({required this.label, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: const Color(0xFF00897B),
      labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87),
    );
  }
}
