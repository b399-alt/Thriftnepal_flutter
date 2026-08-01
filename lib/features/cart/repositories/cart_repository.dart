import 'package:hive/hive.dart';
import '../../item/models/item_model.dart';

class CartRepository {
  final Box<ItemModel> cartBox;

  CartRepository({required this.cartBox});

  List<ItemModel> getCartItems() => cartBox.values.toList();

  Future<void> saveItem(ItemModel item) => cartBox.put(item.id, item);

  Future<void> deleteItem(String itemId) => cartBox.delete(itemId);

  Future<void> clearAll() => cartBox.clear();
}
