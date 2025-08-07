class ViewNonFuleSaleModel {
  String? category;
  List<ProductType>? productType;

  ViewNonFuleSaleModel({this.category, this.productType});

  ViewNonFuleSaleModel.fromJson(Map<String, dynamic> json) {
    category = json['category'];
    if (json['productType'] != null) {
      productType = <ProductType>[];
      json['productType'].forEach((v) {
        productType!.add(new ProductType.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['category'] = this.category;
    if (this.productType != null) {
      data['productType'] = this.productType!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ProductType {
  String? productType;
  List<NonFuelProduct>? product;

  ProductType({this.productType, this.product});

  ProductType.fromJson(Map<String, dynamic> json) {
    productType = json['productType'];
    if (json['product'] != null) {
      product = <NonFuelProduct>[];
      json['product'].forEach((v) {
        product!.add(new NonFuelProduct.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['productType'] = this.productType;
    if (this.product != null) {
      data['product'] = this.product!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class NonFuelProduct {
  String? productName;
  double? uomQty;
  String? paymentType;
  double? total;

  NonFuelProduct({this.productName, this.uomQty, this.paymentType, this.total});

  NonFuelProduct.fromJson(Map<String, dynamic> json) {
    productName = json['productName'] ?? "";
    uomQty = json['uomQty'] ?? 0.0;
    paymentType = json['paymentType'] ?? "";
    total = json['total'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['productName'] = this.productName;
    data['uomQty'] = this.uomQty;
    data['paymentType'] = this.paymentType;
    data['total'] = this.total;
    return data;
  }
}
