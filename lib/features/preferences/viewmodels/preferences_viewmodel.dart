import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../item/models/item_sort_option.dart';

/// Wraps a plain Hive box of primitives for non-sensitive UI preferences:
/// theme mode, last-selected category filter, and sort order. No repository
/// split needed — this is device-local UI state, not business data.
class PreferencesViewModel extends ChangeNotifier {
  final Box box;

  PreferencesViewModel({required this.box});

  static const _themeModeKey = 'themeMode';
  static const _categoryFilterKey = 'categoryFilter';
  static const _sortOptionKey = 'sortOption';

  ThemeMode get themeMode =>
      box.get(_themeModeKey, defaultValue: 'light') == 'dark' ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme() {
    box.put(_themeModeKey, themeMode == ThemeMode.dark ? 'light' : 'dark');
    notifyListeners();
  }

  String? get categoryFilter => box.get(_categoryFilterKey) as String?;

  void setCategoryFilter(String? category) {
    if (category == null) {
      box.delete(_categoryFilterKey);
    } else {
      box.put(_categoryFilterKey, category);
    }
  }

  ItemSortOption get sortOption {
    final raw = box.get(_sortOptionKey, defaultValue: ItemSortOption.newest.name) as String;
    return ItemSortOption.values.firstWhere((e) => e.name == raw, orElse: () => ItemSortOption.newest);
  }

  void setSortOption(ItemSortOption option) {
    box.put(_sortOptionKey, option.name);
  }
}
