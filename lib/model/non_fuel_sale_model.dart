class NonFuleSaleModel {
  String? id;
  String? productCategory;
  String? brand;
  String? productType;
  double? uomQty;
  String? paymentType;
  double? total;

  NonFuleSaleModel(
      {this.id,
      this.productCategory,
      this.brand,
      this.productType,
      this.uomQty,
      this.paymentType,
      this.total});

  NonFuleSaleModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? "";
    productCategory = json['productCategory'] ?? "";
    brand = json['brand'] ?? "";
    productType = json['productType'] ?? "";
    uomQty = json['uomQty'] ?? 0.0;
    paymentType = json['paymentType'] ?? "";
    total = json['total'] ?? 0.0;
  }

  Map<String, dynamic> toCreateNonFuelSaleJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['productCategory'] = this.productCategory;
    data['brand'] = this.brand;
    data['productType'] = this.productType;
    data['uomQty'] = this.uomQty;
    data['paymentType'] = this.paymentType;
    data['total'] = this.total;
    return data;
  }
}
