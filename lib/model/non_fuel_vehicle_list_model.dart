class NonFuelVehicleListModel {
  String driverFullName;
  String vehicleNumber;
  int? createdByUserId;
  int? assignedToUserId;
  int? customerId;
  int? petrolPumpId;
  List<NonFuelProduct> products;

  NonFuelVehicleListModel({
    required this.driverFullName,
    required this.vehicleNumber,
    this.createdByUserId,
    this.assignedToUserId,
    this.customerId,
    required this.petrolPumpId,
    required this.products,
  });

  // ✅ Add this fromJson constructor
  factory NonFuelVehicleListModel.fromJson(Map<String, dynamic> json) {
    return NonFuelVehicleListModel(
      driverFullName: json['driverFullName'] ?? '',
      vehicleNumber: json['vehicleNumber'] ?? '',
      createdByUserId: json['createdByUserId'] ?? 0,
      assignedToUserId: json['assignedToUserId'] ?? 0,
      customerId: json['customerId'] ?? 0,
      petrolPumpId: json['petrolPumpId'] ?? 0,
      products: (json['products'] as List<dynamic>)
          .map((item) => NonFuelProduct.fromJson(
              item)) // Convert List of Maps to List<Product>
          .toList(),
    );
  }
  Map<String, dynamic> toMapJsons() => {
        "driverFullName": driverFullName,
        "vehicleNumber": vehicleNumber,
        "createdByUserId": createdByUserId,
        "assignedToUserId": assignedToUserId,
        "customerId": customerId,
        "petrolPumpId": petrolPumpId,
        "products": products.map((p) => p.updateToJson()).toList(),
      };

  Map<String, dynamic> toJson() => {
        "driverFullName": driverFullName,
        "vehicleNumber": vehicleNumber,
        "createdByUserId": createdByUserId,
        "assignedToUserId": assignedToUserId,
        "customerId": customerId,
        "petrolPumpId": petrolPumpId,
        "products": products.map((p) => p.toJson()).toList(),
      };
}

// ✅ Also add fromJson to Product class
class NonFuelProduct {
  String? creditId;
  String productCategory;
  String productName;
  String productType;
  double? uomQuantity;
  String? paymentType;
  double price;

  NonFuelProduct({
    this.creditId,
    required this.productCategory,
    required this.productName,
    required this.productType,
    required this.uomQuantity,
    this.paymentType,
    required this.price,
  });

  // ✅ Add this fromJson constructor
  factory NonFuelProduct.fromJson(Map<String, dynamic> json) {
    return NonFuelProduct(
      productCategory: json['productCategory'] ?? '',
      productName: json['productName'] ?? '',
      price: json['price'] ?? 0.0,
      productType: json['productType'] ?? '',
      paymentType: json['paymentType'] ?? '',
      uomQuantity: (json['uomQuantity'] as num?)?.toDouble() ?? 0.0,
    );
  }

  NonFuelProduct copy() {
    return NonFuelProduct(
      creditId: creditId,
      productCategory: productCategory,
      productName: productName,
      productType: productType,
      uomQuantity: uomQuantity,
      paymentType: paymentType,
      price: price,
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

  @override
  bool operator ==(Object other) {
    return other is NonFuelProduct &&
        other.creditId == creditId &&
        other.productCategory == productCategory &&
        other.productName == productName &&
        other.productType == productType &&
        other.uomQuantity == uomQuantity &&
        other.paymentType == paymentType &&
        other.price == price;
  }

  @override
  int get hashCode => Object.hash(
        creditId,
        productCategory,
        productName,
        productType,
        uomQuantity,
        paymentType,
        price,
      );
}
