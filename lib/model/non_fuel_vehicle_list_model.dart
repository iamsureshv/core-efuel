class NonFuelVehicleListModel {
  String driverFullName;
  String vehicleNumber;
  String createdBy;
  String createdByEmailId;
  int? customerId;
  List<Product> products;

  NonFuelVehicleListModel({
    required this.driverFullName,
    required this.vehicleNumber,
    required this.createdBy,
    required this.createdByEmailId,
    required this.customerId,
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
}

// ✅ Also add fromJson to Product class
class Product {
  String? creditId;
  String productCategory;
  String productName;
  String productType;
  double? uomQuantity;
  String amount;

  Product({
    this.creditId,
    required this.productCategory,
    required this.productName,
    required this.productType,
    required this.uomQuantity,
    required this.amount,
  });

  // ✅ Add this fromJson constructor
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      productCategory: json['productCategory'] ?? '',
      productName: json['productName'] ?? '',
      amount: json['amount'] ?? '',
      productType: json['productType'] ?? '',
      uomQuantity: (json['uomQuantity'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        "productCategory": productCategory,
        "productName": productName,
        "amount": amount,
        "productType": productType,
        "uomQuantity": uomQuantity,
      };

  Map<String, dynamic> updateToJson() => {
        "creditId": creditId,
        "productCategory": productCategory,
        "productName": productName,
        "amount": amount,
        "productType": productType,
        "uomQuantity": uomQuantity,
      };
}
