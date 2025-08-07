class NonFuelStockItemModel {
  String? selectedCategory;
  String? selectedBrand;
  DateTime? expirationDate;
  String productType;
  String stockQuantity;
  String price;

  NonFuelStockItemModel({
    this.selectedCategory,
    this.selectedBrand,
    this.expirationDate,
    this.productType = '',
    this.stockQuantity = '',
    this.price = '',
  });
}

extension CopyWith on NonFuelStockItemModel {
  NonFuelStockItemModel copyWith({
    String? selectedCategory,
    String? selectedBrand,
    DateTime? expirationDate,
    String? productType,
    String? stockQuantity,
    String? price,
  }) {
    return NonFuelStockItemModel(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedBrand: selectedBrand ?? this.selectedBrand,
      expirationDate: expirationDate ?? this.expirationDate,
      productType: productType ?? this.productType,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      price: price ?? this.price,
    );
  }
}
