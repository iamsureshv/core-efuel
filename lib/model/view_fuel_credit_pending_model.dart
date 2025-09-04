class ViewFuelCreditPendingApprovalModel {
  int? customerId;
  String? customerName;
  String? approvedBy;
  String? createdBy;
  String? createdDate;
  double? totalAmount;
  List<PendingVehicleDetails>? vehicleDetails;

  ViewFuelCreditPendingApprovalModel(
      {this.customerId,
      this.customerName,
      this.approvedBy,
      this.createdBy,
      this.createdDate,
      this.totalAmount,
      this.vehicleDetails});

  ViewFuelCreditPendingApprovalModel.fromJson(Map<String, dynamic> json) {
    customerId = json['customerId'] ?? "";
    customerName = json['customerName'] ?? "";
    approvedBy = json['approvedBy'] ?? "";
    createdBy = json['createdBy'] ?? "";
    createdDate = json['createdDate'] ?? "";
    totalAmount = json['totalAmount'] ?? 0.0;

    if (json['vehicleDetails'] != null) {
      vehicleDetails = <PendingVehicleDetails>[];
      json['vehicleDetails'].forEach((v) {
        vehicleDetails!.add(new PendingVehicleDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['customerId'] = this.customerId;
    data['customerName'] = this.customerName;
    data['approvedBy'] = this.approvedBy;
    data['createdBy'] = this.createdBy;
    data['createdDate'] = this.createdDate;
    data['totalAmount'] = this.totalAmount;

    if (this.vehicleDetails != null) {
      data['vehicleDetails'] =
          this.vehicleDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PendingVehicleDetails {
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

  PendingVehicleDetails(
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

  PendingVehicleDetails.fromJson(Map<String, dynamic> json) {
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
