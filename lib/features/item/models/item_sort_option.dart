enum ItemSortOption { newest, priceLowToHigh, priceHighToLow }

extension ItemSortOptionLabel on ItemSortOption {
  String get label {
    switch (this) {
      case ItemSortOption.newest:
        return 'Newest first';
      case ItemSortOption.priceLowToHigh:
        return 'Price: Low to High';
      case ItemSortOption.priceHighToLow:
        return 'Price: High to Low';
    }
  }
}
