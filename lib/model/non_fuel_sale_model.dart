class NonFuleSaleModel {
  String? id;
  int? userId;
  int? petrolPumpId;
  String? productCategory;
  String? productName;
  String? productType;
  double? uomQty;
  String? paymentType;
  double? total;

  NonFuleSaleModel(
      {this.id,
      this.userId,
      required this.petrolPumpId,
      this.productCategory,
      this.productName,
      this.productType,
      this.uomQty,
      this.paymentType,
      this.total});

  NonFuleSaleModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? "";
    userId = json['userId'] ?? 0;
    petrolPumpId = json['petrolPumpId'] ?? 0;
    productCategory = json['productCategory'] ?? "";
    productName = json['productName'] ?? "";
    productType = json['productType'] ?? "";
    uomQty = json['uomQty'] ?? 0.0;
    paymentType = json['paymentType'] ?? "";
    total = json['total'] ?? 0.0;
  }

  Map<String, dynamic> toCreateNonFuelSaleJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['productCategory'] = this.productCategory;
    data['userId'] = this.userId;
    data['petrolPumpId'] = this.petrolPumpId;
    data['productName'] = this.productName;
    data['productType'] = this.productType;
    data['uomQty'] = this.uomQty;
    data['paymentType'] = this.paymentType;
    data['total'] = this.total;
    return data;
  }
}
