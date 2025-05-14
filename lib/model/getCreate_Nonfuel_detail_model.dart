class GetCreateNonFuelDetails {
  String? status;
  String? message;
  List<NonFuelSale>? nonFuelSales;

  GetCreateNonFuelDetails({this.status, this.message, this.nonFuelSales});

  factory GetCreateNonFuelDetails.fromJson(Map<String, dynamic> json) {
    return GetCreateNonFuelDetails(
      status: json["status"],
      message: json["message"],
      nonFuelSales: (json["Non_fuel_Sale"] as List?)
          ?.map((e) => NonFuelSale.fromJson(e))
          .toList(),
    );
  }
}

class NonFuelSale {
  String? category;
  List<ProductType>? productType;

  NonFuelSale({this.category, this.productType});

  factory NonFuelSale.fromJson(Map<String, dynamic> json) {
    return NonFuelSale(
      category: json["category"],
      productType: (json["productType"] as List?)
          ?.map((e) => ProductType.fromJson(e))
          .toList(),
    );
  }
}

class ProductType {
  String? productType;
  List<Product>? product;

  ProductType({this.productType, this.product});

  factory ProductType.fromJson(Map<String, dynamic> json) {
    return ProductType(
      productType: json["productType"],
      product: (json["product"] as List?)
          ?.map((e) => Product.fromJson(e))
          .toList(),
    );
  }
}

class Product {
  String? productName;
  double? uomQty;
  double? total;
  String? paymentType;

  Product({this.productName, this.uomQty, this.total, this.paymentType});

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      productName: json["productName"],
      uomQty: (json["uomQty"] as num?)?.toDouble(),
      total: (json["total"] as num?)?.toDouble(),
      paymentType: json["paymentType"],
    );
  }
}
