import 'package:flutter/foundation.dart';
import '../../item/models/item_model.dart';
import '../repositories/cart_repository.dart';

/// Local-only cart: each second-hand item is unique, so the cart is a set
/// of distinct item ids rather than a quantity-based basket. Persisted to
/// Hive so the cart survives closing and reopening the app.
class CartViewModel extends ChangeNotifier {
  final CartRepository repository;

  CartViewModel({required this.repository}) {
    _items = repository.getCartItems();
  }

  late List<ItemModel> _items;

  List<ItemModel> get items => List.unmodifiable(_items);

  double get total => _items.fold(0, (sum, item) => sum + item.price);

  bool contains(String itemId) => _items.any((i) => i.id == itemId);

  Future<void> addItem(ItemModel item) async {
    if (contains(item.id)) return;
    _items.add(item);
    notifyListeners();
    await repository.saveItem(item);
  }

  Future<void> removeItem(String itemId) async {
    _items.removeWhere((i) => i.id == itemId);
    notifyListeners();
    await repository.deleteItem(itemId);
  }

  Future<void> clear() async {
    _items.clear();
    notifyListeners();
    await repository.clearAll();
  }
}
