class HiveConstants {
  // Box names
  static const String itemCacheBox = 'item_cache_box';
  static const String cartBox = 'cart_box';
  static const String recentlyViewedBox = 'recently_viewed_box';
  static const String preferencesBox = 'preferences_box';

  // Named instances for boxes that share a value type (Box<ItemModel>)
  static const String itemCacheBoxInstance = 'itemCacheBox';
  static const String cartBoxInstance = 'cartBox';

  // TypeAdapter ids
  static const int itemModelTypeId = 0;
  static const int recentlyViewedModelTypeId = 1;

  static const int maxRecentlyViewed = 20;
}
