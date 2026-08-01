import 'dart:async';

import 'package:flutter/foundation.dart';
import '../../../core/network/connectivity_service.dart';
import '../models/item_model.dart';
import '../models/item_sort_option.dart';
import '../repositories/item_repository.dart';

enum ItemLoadStatus { initial, loading, loaded, error }

class ItemViewModel extends ChangeNotifier {
  final ItemRepository repository;
  final ConnectivityService connectivityService;

  ItemViewModel({required this.repository, required this.connectivityService}) {
    _connectivitySub = connectivityService.onStatusChange.listen((online) {
      if (online && _isOffline) loadItems(silent: true);
      _isOffline = !online;
    });
  }

  ItemLoadStatus _status = ItemLoadStatus.initial;
  List<ItemModel> _items = [];
  String? _errorMessage;
  bool _isOffline = false;
  StreamSubscription<bool>? _connectivitySub;

  String? _categoryFilter;
  String _searchQuery = '';
  ItemSortOption _sortOption = ItemSortOption.newest;

  ItemLoadStatus _myItemsStatus = ItemLoadStatus.initial;
  List<ItemModel> _myItems = [];
  String? _myItemsError;

  bool _isSubmitting = false;
  String? _submitError;

  List<ItemModel> _recentlyViewed = [];

  ItemLoadStatus get status => _status;
  List<ItemModel> get items => _items;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ItemLoadStatus.loading;
  bool get isOffline => _isOffline;
  String? get categoryFilter => _categoryFilter;
  String get searchQuery => _searchQuery;
  ItemSortOption get sortOption => _sortOption;

  ItemLoadStatus get myItemsStatus => _myItemsStatus;
  List<ItemModel> get myItems => _myItems;
  String? get myItemsError => _myItemsError;
  bool get isMyItemsLoading => _myItemsStatus == ItemLoadStatus.loading;

  bool get isSubmitting => _isSubmitting;
  String? get submitError => _submitError;

  List<ItemModel> get recentlyViewed => _recentlyViewed;

  /// Applies a previously persisted category filter/sort choice without
  /// triggering a network call — used to restore state on app launch.
  void restorePreferences({String? category, ItemSortOption? sort}) {
    _categoryFilter = category;
    if (sort != null) _sortOption = sort;
  }

  List<ItemModel> _applySort(List<ItemModel> items) {
    final sorted = List<ItemModel>.from(items);
    switch (_sortOption) {
      case ItemSortOption.newest:
        sorted.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
        break;
      case ItemSortOption.priceLowToHigh:
        sorted.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ItemSortOption.priceHighToLow:
        sorted.sort((a, b) => b.price.compareTo(a.price));
        break;
    }
    return sorted;
  }

  void setSortOption(ItemSortOption option) {
    _sortOption = option;
    _items = _applySort(_items);
    notifyListeners();
  }

  /// Shows cached items immediately (if any), then fetches fresh data.
  Future<void> loadItemsWithCache() async {
    final cached = await repository.getCachedItems();
    cached.fold((failure) {}, (cachedItems) {
      final filtered = cachedItems
          .where((item) => item.matchesFilters(category: _categoryFilter, query: _searchQuery))
          .toList();
      if (filtered.isNotEmpty) {
        _items = _applySort(filtered);
        _status = ItemLoadStatus.loaded;
        notifyListeners();
      }
    });
    await loadItems();
  }

  Future<void> loadItems({bool silent = false}) async {
    if (!silent) {
      _status = ItemLoadStatus.loading;
      notifyListeners();
    }

    final result = await repository.getItems(
      category: _categoryFilter,
      query: _searchQuery.isEmpty ? null : _searchQuery,
    );
    _isOffline = !(await connectivityService.isOnline());

    result.fold(
      (failure) {
        if (!silent) {
          _errorMessage = failure.message;
          _status = ItemLoadStatus.error;
          notifyListeners();
        }
      },
      (items) {
        _items = _applySort(items);
        _status = ItemLoadStatus.loaded;
        _errorMessage = null;
        notifyListeners();
      },
    );
  }

  void setCategoryFilter(String? category) {
    _categoryFilter = category;
    loadItems();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    loadItems();
  }

  Future<void> loadMyItems() async {
    _myItemsStatus = ItemLoadStatus.loading;
    notifyListeners();

    final result = await repository.getMyItems();

    result.fold(
      (failure) {
        _myItemsError = failure.message;
        _myItemsStatus = ItemLoadStatus.error;
        notifyListeners();
      },
      (items) {
        _myItems = items;
        _myItemsStatus = ItemLoadStatus.loaded;
        notifyListeners();
      },
    );
  }

  Future<ItemModel?> getItemById(String id) async {
    final result = await repository.getItemById(id);
    return result.fold((failure) => null, (item) => item);
  }

  Future<void> loadRecentlyViewed() async {
    final result = await repository.getRecentlyViewed();
    result.fold((failure) {}, (items) {
      _recentlyViewed = items;
      notifyListeners();
    });
  }

  Future<void> recordView(ItemModel item) async {
    await repository.recordRecentlyViewed(item);
    await loadRecentlyViewed();
  }

  Future<bool> createItem({
    required String title,
    required String description,
    required String category,
    String? condition,
    String? size,
    required double price,
    String? imageUrl,
  }) async {
    _isSubmitting = true;
    _submitError = null;
    notifyListeners();

    final result = await repository.createItem(
      title: title,
      description: description,
      category: category,
      condition: condition,
      size: size,
      price: price,
      imageUrl: imageUrl,
    );

    return result.fold(
      (failure) {
        _submitError = failure.message;
        _isSubmitting = false;
        notifyListeners();
        return false;
      },
      (item) {
        _isSubmitting = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> updateItem(String id, Map<String, dynamic> updates) async {
    _isSubmitting = true;
    _submitError = null;
    notifyListeners();

    final result = await repository.updateItem(id, updates);

    return result.fold(
      (failure) {
        _submitError = failure.message;
        _isSubmitting = false;
        notifyListeners();
        return false;
      },
      (item) {
        _isSubmitting = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> deleteItem(String id) async {
    final result = await repository.deleteItem(id);
    return result.fold(
      (failure) {
        _submitError = failure.message;
        notifyListeners();
        return false;
      },
      (_) {
        _myItems = _myItems.where((i) => i.id != id).toList();
        _items = _items.where((i) => i.id != id).toList();
        notifyListeners();
        return true;
      },
    );
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }
}
