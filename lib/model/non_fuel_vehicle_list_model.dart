class NonFuelVehicleListModel {
  String driverFullName;
  String vehicleNumber;
  String? createdBy;
  String? createdByEmailId;
  int? customerId;
  int? petrolPumpId;
  List<Product> products;

  NonFuelVehicleListModel({
    required this.driverFullName,
    required this.vehicleNumber,
    this.createdBy,
    this.createdByEmailId,
    this.customerId,
    required this.petrolPumpId,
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
      petrolPumpId: json['petrolPumpId'] ?? 0,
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
        "petrolPumpId": petrolPumpId,
        "products": products.map((p) => p.updateToJson()).toList(),
      };

  Map<String, dynamic> toJson() => {
        "driverFullName": driverFullName,
        "vehicleNumber": vehicleNumber,
        "createdBy": createdBy,
        "createdByEmailId": createdByEmailId,
        "customerId": customerId,
        "petrolPumpId": petrolPumpId,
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
