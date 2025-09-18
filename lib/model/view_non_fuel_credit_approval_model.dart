class ViewNonFuelCreditPendingApprovalModel {
  String? customerName;
  int? customerId;
  String? createdBy;
  String? approvedBy;
  String? createdDate;
  String? driverName;
  String? driverPhoto;
  String? receiptPhoto;
  String? vehicleNumber;
  double? totalAmount;
  List<ProductDetails>? productDetails;

  ViewNonFuelCreditPendingApprovalModel({
    this.customerName,
    this.customerId,
    this.createdBy,
    this.approvedBy,
    this.createdDate,
    this.driverName,
    this.driverPhoto,
    this.receiptPhoto,
    this.vehicleNumber,
    this.productDetails,
    this.totalAmount,
  });

  ViewNonFuelCreditPendingApprovalModel.fromJson(Map<String, dynamic> json) {
    customerName = json['customerName'] ?? "";
    customerId = json['customerId'] ?? 0;
    createdBy = json['createdBy'] ?? '';
    approvedBy = json['approvedBy'] ?? "";
    createdDate = json['createdDate'] ?? "";
    driverName = json['driverName'] ?? "";
    driverPhoto = json['driverPhoto'] ?? "";
    receiptPhoto = json['receiptPhoto'] ?? "";
    vehicleNumber = json['vehicleNumber'] ?? "";
    totalAmount = json['totalAmount'] ?? 0.0;
    if (json['productDetails'] != null) {
      productDetails = <ProductDetails>[];
      json['productDetails'].forEach((v) {
        productDetails!.add(new ProductDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['customerName'] = this.customerName;
    data['customerId'] = this.customerId;
    data['createdBy'] = this.createdBy;
    data['approvedBy'] = this.approvedBy;
    data['createdDate'] = this.createdDate;
    data['driverName'] = this.driverName;
    data['vehicleNumber'] = this.vehicleNumber;
    if (this.productDetails != null) {
      data['productDetails'] =
          this.productDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ProductDetails {
  String? productCategory;
  String? productType;
  String? productName;
  int? creditId;
  int? productId;
  double? amount;
  double? price;
  double? givenQuantity;
  double? requestedQuantity;
  double? approvedQuantity;

  ProductDetails(
      {this.productCategory,
      this.productType,
      this.productName,
      this.creditId,
      this.productId,
      this.amount,
      this.price,
      this.givenQuantity,
      this.requestedQuantity,
      this.approvedQuantity});

  ProductDetails.fromJson(Map<String, dynamic> json) {
    productCategory = json['productCategory'] ?? "";
    productType = json['productType'] ?? "";
    productName = json['productName'] ?? "";
    creditId = json['creditId'] ?? 0;
    productId = json['productId'] ?? 0;
    amount = json['amount'] ?? 0.0;
    givenQuantity = json["givenQuantity"] ?? 0.0;
    price = json['price'] ?? 0.0;
    requestedQuantity = json['requestedQuantity'] ?? 0.0;
    approvedQuantity = json['approvedQuantity'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['productCategory'] = this.productCategory;
    data['productType'] = this.productType;
    data['productName'] = this.productName;
    data['creditId'] = this.creditId;
    data['productId'] = this.productId;
    data['amount'] = this.amount;
    data['givenQuantity'] = this.givenQuantity;
    data['price'] = this.price;
    data['requestedQuantity'] = this.requestedQuantity;
    data['approvedQuantity'] = this.approvedQuantity;
    return data;
  }
}

extension ProductCopy on ProductDetails {
  ProductDetails copy() {
    return ProductDetails(
      creditId: this.creditId,
      productCategory: this.productCategory,
      productName: this.productName,
      productType: this.productType,
      requestedQuantity: this.requestedQuantity,
      price: this.price,
    );
  }
}
