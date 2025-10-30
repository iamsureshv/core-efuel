class ViewNonFuleStockLevelModel {
  String? message;
  List<NonFuelStockList>? nonFuelStockList;

  ViewNonFuleStockLevelModel({this.message, this.nonFuelStockList});

  ViewNonFuleStockLevelModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['Non_Fuel_stock_list'] != null) {
      nonFuelStockList = <NonFuelStockList>[];
      json['Non_Fuel_stock_list'].forEach((v) {
        nonFuelStockList!.add(new NonFuelStockList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.nonFuelStockList != null) {
      data['Non_Fuel_stock_list'] =
          this.nonFuelStockList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class NonFuelStockList {
  String? category;
  List<NonProductType>? productType;

  NonFuelStockList({this.category, this.productType});

  NonFuelStockList.fromJson(Map<String, dynamic> json) {
    category = json['category'];
    if (json['productType'] != null) {
      productType = <NonProductType>[];
      json['productType'].forEach((v) {
        productType!.add(new NonProductType.fromJson(v));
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

class NonProductType {
  String? productType;
  List<NonFuelProducts>? product;

  NonProductType({this.productType, this.product});

  NonProductType.fromJson(Map<String, dynamic> json) {
    productType = json['productType'];
    if (json['product'] != null) {
      product = <NonFuelProducts>[];
      json['product'].forEach((v) {
        product!.add(new NonFuelProducts.fromJson(v));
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

class NonFuelProducts {
  int? id;
  String? productName;
  String? productCategory;
  String? productType;
  double? quantity;
  String? expiryDay;
  double? price;

  NonFuelProducts(
      {this.id,
      this.productName,
      this.productCategory,
      this.productType,
      this.quantity,
      this.expiryDay,
      this.price});

  NonFuelProducts.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    productName = json['productName'] ?? "";
    productCategory = json['productCategory'] ?? "";
    productType = json['productType'] ?? "";
    quantity = json['quantity'] ?? 0.0;
    expiryDay = json['expiryDay'] ?? "";
    price = json['price'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['productName'] = this.productName;
    data['productCategory'] = this.productCategory;
    data['productType'] = this.productType;
    data['quantity'] = this.quantity;
    data['expiryDay'] = this.expiryDay;
    data['price'] = this.price;
    return data;
  }
}
