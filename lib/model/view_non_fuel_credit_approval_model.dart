// class ViewNonFuelCreditPendingApprovalModel {
//   String? customerName;
//   String? createdBy;
//   String? createdDate;
//   List<ProductDetails>? productDetails;

//   ViewNonFuelCreditPendingApprovalModel(
//       {this.customerName,
//       this.createdBy,
//       this.createdDate,
//       this.productDetails});

//   ViewNonFuelCreditPendingApprovalModel.fromJson(Map<String, dynamic> json) {
//     customerName = json['customer_name'] ?? "";
//     createdBy = json['created_by'] ?? "";
//     createdDate = json['created_date'] ?? "";
//     if (json['productDetails'] != null) {
//       productDetails = <ProductDetails>[];
//       json['productDetails'].forEach((v) {
//         productDetails!.add(new ProductDetails.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['customer_name'] = this.customerName;
//     data['created_by'] = this.createdBy;
//     data['created_date'] = this.createdDate;
//     if (this.productDetails != null) {
//       data['productDetails'] =
//           this.productDetails!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class ProductDetails {
//   String? productCategory;
//   String? productType;
//   String? productName;
//   int? creditId;
//   double? requestedQuantity;

//   ProductDetails(
//       {this.productCategory,
//       this.productType,
//       this.productName,
//       this.creditId,
//       this.requestedQuantity});

//   ProductDetails.fromJson(Map<String, dynamic> json) {
//     productCategory = json['product_category'] ?? "";
//     productType = json['product_type'] ?? "";
//     productName = json['product_name'] ?? "";
//     creditId = json['credit_id'];
//     requestedQuantity = json['requested_quantity'] ?? 0.0;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['product_category'] = this.productCategory;
//     data['product_type'] = this.productType;
//     data['product_name'] = this.productName;
//     data['credit_id'] = this.creditId;
//     data['requested_quantity'] = this.requestedQuantity;
//     return data;
//   }
// }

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
  List<ProductDetails>? productDetails;

  ViewNonFuelCreditPendingApprovalModel(
      {this.customerName,
      this.customerId,
      this.createdBy,
      this.approvedBy,
      this.createdDate,
      this.driverName,
      this.driverPhoto,
      this.receiptPhoto,
      this.vehicleNumber,
      this.productDetails});

  ViewNonFuelCreditPendingApprovalModel.fromJson(Map<String, dynamic> json) {
    customerName = json['customer_name'] ?? "";
    customerId = json['customerId'] ?? 0;
    createdBy = json['createdBy'] ?? '';
    approvedBy = json['approvedBy'] ?? "";
    createdDate = json['createdDate'] ?? "";
    driverName = json['driverName'] ?? "";
    driverPhoto = json['driverPhoto'] ?? "";
    receiptPhoto = json['receiptPhoto'] ?? "";

    vehicleNumber = json['vehicleNumber'] ?? "";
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
    // data['driverName'] = this.driverName;

    // data['driverName'] = this.driverName;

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
  double? requestedQuantity;
  double? approvedQuantity;

  ProductDetails(
      {this.productCategory,
      this.productType,
      this.productName,
      this.creditId,
      this.productId,
      this.amount,
      this.requestedQuantity,
      this.approvedQuantity});

  ProductDetails.fromJson(Map<String, dynamic> json) {
    productCategory = json['productCategory'] ?? "";
    productType = json['productType'] ?? "";
    productName = json['productName'] ?? "";
    creditId = json['creditId'] ?? 0;
    productId = json['productId'] ?? 0;
    amount = json['amount'] ?? 0.0;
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
    data['requestedQuantity'] = this.requestedQuantity;
    data['approvedQuantity'] = this.approvedQuantity;
    return data;
  }
}
