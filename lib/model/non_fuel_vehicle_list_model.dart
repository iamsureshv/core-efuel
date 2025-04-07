class NonFuelVehicleListModel {
  String driverFullName;
  String vehicleNumber;
  String? createdBy;
  String? createdByEmailId;
  int? customerId;
  List<Product> products;

  NonFuelVehicleListModel({
    required this.driverFullName,
    required this.vehicleNumber,
    this.createdBy,
    this.createdByEmailId,
    this.customerId,
    required this.products,
  });

  // ✅ Add this fromJson constructor
  factory NonFuelVehicleListModel.fromJson(Map<String, dynamic> json) {
    return NonFuelVehicleListModel(
      driverFullName: json['driverFullName'] ?? '',
      vehicleNumber: json['vehicleNumber'] ?? '',
      createdBy: json['createdBy'] ?? '',
      createdByEmailId: json['createdByEmailId'] ?? '',
      customerId: json['customerId'] ?? 0,
      products: (json['products'] as List<dynamic>)
          .map((item) =>
              Product.fromJson(item)) // Convert List of Maps to List<Product>
          .toList(),
    );
  }
  Map<String, dynamic> toMapJsons() => {
        "driverFullName": driverFullName,
        "vehicleNumber": vehicleNumber,
        "createdBy": createdBy,
        "createdByEmailId": createdByEmailId,
        "customerId": customerId,
        "products": products.map((p) => p.updateToJson()).toList(),
      };

  Map<String, dynamic> toJson() => {
        "driverFullName": driverFullName,
        "vehicleNumber": vehicleNumber,
        "createdBy": createdBy,
        "createdByEmailId": createdByEmailId,
        "customerId": customerId,
        "products": products.map((p) => p.toJson()).toList(),
      };

  // Map<String, dynamic> toNonFuleSaleCreateJson() => {
  //       // "driverFullName": driverFullName,
  //       // "vehicleNumber": vehicleNumber,
  //       // "createdBy": createdBy,
  //       // "createdByEmailId": createdByEmailId,
  //       // "customerId": customerId,
  //       "products": products.map((p) => p.toJson()).toList(),
  //     };

  // [{"driverFullName":"","vehicleNumber":"","createdBy":null,"createdByEmailId":null,"customerId":null,"products":[{"productCategory":"Lubricant","productName":"2T","price":3000.0,"productType":"Servo","uomQuantity":10.0}]}];
}

// ✅ Also add fromJson to Product class
class Product {
  String? creditId;
  String productCategory;
  String productName;
  String productType;
  double? uomQuantity;
  String? paymentType;
  double price;

  Product({
    this.creditId,
    required this.productCategory,
    required this.productName,
    required this.productType,
    required this.uomQuantity,
    this.paymentType,
    required this.price,
  });

  // ✅ Add this fromJson constructor
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      productCategory: json['productCategory'] ?? '',
      productName: json['productName'] ?? '',
      price: json['price'] ?? 0.0,
      productType: json['productType'] ?? '',
      paymentType: json['paymentType'] ?? '',
      uomQuantity: (json['uomQuantity'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        "productCategory": productCategory,
        "productName": productName,
        "price": price,
        "productType": productType,
        "uomQuantity": uomQuantity,
      };






  Map<String, dynamic> updateToJson() => {
        "creditId": creditId,
        "productCategory": productCategory,
        "productName": productName,
        "price": price,
        "productType": productType,
        "uomQuantity": uomQuantity,
      };
}
