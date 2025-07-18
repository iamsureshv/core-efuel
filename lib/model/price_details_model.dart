class PriceDetailsModel {
  String? quantity;
  double? price;
  String? productType;
  String? fuelType;
  String? productName;
  String? productCategory;

  PriceDetailsModel(
      {this.quantity,
      this.price,
      this.productType,
      this.fuelType,
      this.productName,
      this.productCategory});

  PriceDetailsModel.fromJson(Map<String, dynamic> json) {
    quantity = json['quantity'] ?? "";
    price = json['price'] ?? 0.0;
    productType = json['product_type'] ?? "";
    fuelType = json['fuelType'] ?? "";
    productName = json['product_name'] ?? "";
    productCategory = json['product_category'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['quantity'] = this.quantity;
    data['price'] = this.price;
    data['product_type'] = this.productType;
    data['product_name'] = this.productName;
    data['product_category'] = this.productCategory;
    return data;
  }
}
