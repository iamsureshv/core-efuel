class ViewFuelCreditPendingApprovalModel {
  String? customerName;
  String? approvedBy;
  String? createdBy;
  String? createdDate;
  List<VehicleDetails>? vehicleDetails;

  ViewFuelCreditPendingApprovalModel(
      {this.customerName,
      this.approvedBy,
      this.createdBy,
      this.createdDate,
      this.vehicleDetails});

  ViewFuelCreditPendingApprovalModel.fromJson(Map<String, dynamic> json) {
    customerName = json['customerName'] ?? "";
    approvedBy = json['approvedBy'] ?? "";
    createdBy = json['createdBy'] ?? "";
    createdDate = json['createdDate'] ?? "";
    if (json['vehicleDetails'] != null) {
      vehicleDetails = <VehicleDetails>[];
      json['vehicleDetails'].forEach((v) {
        vehicleDetails!.add(new VehicleDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['customerName'] = this.customerName;
    data['approvedBy'] = this.approvedBy;
    data['createdBy'] = this.createdBy;
    data['createdDate'] = this.createdDate;
    if (this.vehicleDetails != null) {
      data['vehicleDetails'] =
          this.vehicleDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class VehicleDetails {
  String? driverName;
  String? vehicleNumber;
  String? recipientName;
  double? totalAmount;
  String? fuelType;
  String? fillType;
  int? creditId;
  int? vehicleId;
  double? price;

  double? requestedLitres;
  double? approvedLitres;

  VehicleDetails(
      {this.driverName,
      this.vehicleNumber,
      this.recipientName,
      this.totalAmount,
      this.fuelType,
      this.fillType,
      this.creditId,
      this.vehicleId,
      this.price,
      this.requestedLitres,
      this.approvedLitres});

  VehicleDetails.fromJson(Map<String, dynamic> json) {
    driverName = json['driverName'] ?? "";
    vehicleNumber = json['vehicleNumber'] ?? "";
    recipientName = json['recipientName'] ?? "";
    fuelType = json['fuelType'] ?? "";
    fillType = json['fillType'] ?? "";
    creditId = json['creditId'] ?? 0;
    vehicleId = json['vehicleId'] ?? 0;
    price = json['price'] ?? 0.0;
    totalAmount = json['totalAmount'] ?? 0.0;
    requestedLitres = json['requestedLitres'] ?? 0.0;
    approvedLitres = json['approvedLitres'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['driverName'] = this.driverName;
    data['vehicleNumber'] = this.vehicleNumber;
    data['recipientName'] = this.recipientName;
    data['fuelType'] = this.fuelType;
    data['fillType'] = this.fillType;
    data['creditId'] = this.creditId;
    data['vehicleId'] = this.vehicleId;
    data['price'] = this.price;
    data['totalAmount'] = this.totalAmount;
    data['requestedLitres'] = this.requestedLitres;
    data['approvedLitres'] = this.approvedLitres;

    return data;
  }
}


// class ViewFuelCreditPendingApprovalModel {
//   String? customerName;
//   String? createdBy;
//   String? createdDate;
//   List<VehicleDetails>? vehicleDetails;

//   ViewFuelCreditPendingApprovalModel(
//       {this.customerName,
//       this.createdBy,
//       this.createdDate,
//       this.vehicleDetails});

//   ViewFuelCreditPendingApprovalModel.fromJson(Map<String, dynamic> json) {
//     customerName = json['customer name'] ?? "";
//     createdBy = json['created by'] ?? "";
//     createdDate = json['created date'] ?? "";
//     if (json['vehicleDetails'] != null) {
//       vehicleDetails = <VehicleDetails>[];
//       json['vehicleDetails'].forEach((v) {
//         vehicleDetails!.add(new VehicleDetails.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['customer name'] = this.customerName;
//     data['created by'] = this.createdBy;
//     data['created date'] = this.createdDate;
//     if (this.vehicleDetails != null) {
//       data['vehicleDetails'] =
//           this.vehicleDetails!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class VehicleDetails {
//   String? driverName;
//   String? vehicleNumber;
//   String? fuelType;
//   String? fillType;
//   double? requestedLitres;

//   VehicleDetails(
//       {this.driverName,
//       this.vehicleNumber,
//       this.fuelType,
//       this.fillType,
//       this.requestedLitres});

//   VehicleDetails.fromJson(Map<String, dynamic> json) {
//     driverName = json['driver name'] ?? "";
//     vehicleNumber = json['vehicle number'] ?? "";
//     fuelType = json['fuel type'] ?? "";
//     fillType = json['fill type'] ?? "";
//     requestedLitres = json['requested litres'] ?? 0.0;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['driver name'] = this.driverName;
//     data['vehicle number'] = this.vehicleNumber;
//     data['fuel type'] = this.fuelType;
//     data['fill type'] = this.fillType;
//     data['requested litres'] = this.requestedLitres;
//     return data;
//   }
// }
