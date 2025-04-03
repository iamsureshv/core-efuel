class PriceDetailsModel {
  String? quantity;
  String? price;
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
    price = json['price'] ?? "";
    productType = json['productType'] ?? "";
    fuelType = json['fuelType'] ?? "";
    productName = json['productName'] ?? "";
    productCategory = json['productCategory'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['quantity'] = this.quantity;
    data['price'] = this.price;
    data['productType'] = this.productType;
    data['productName'] = this.productName;
    data['productCategory'] = this.productCategory;
    return data;
  }
}
