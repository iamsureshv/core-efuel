class ViewFuelCreditApprovedModel {
  String? customerName;
  String? createdBy;
  String? createdDate;
  double? amount;
  List<VehicleDetails>? vehicleDetails;

  ViewFuelCreditApprovedModel(
      {this.customerName,
      this.createdBy,
      this.createdDate,
      this.amount,
      this.vehicleDetails});

  ViewFuelCreditApprovedModel.fromJson(Map<String, dynamic> json) {
    customerName = json['customerName'] ?? "";
    createdBy = json['createdBy'] ?? "";
    createdDate = json['createdDate'] ?? "";
    amount = json['amount'] ?? 0.0;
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
    data['createdBy'] = this.createdBy;
    data['createdDate'] = this.createdDate;
    data['amount'] = this.amount;
    if (this.vehicleDetails != null) {
      data['vehicleDetails'] =
          this.vehicleDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class VehicleDetails {
  String? vehicleNumber;
  String? fuelType;
  String? fillType;
  double? requestedLitres;
  double? approvedLitres;
  double? givenLitres;
  double? amount;
  String? driverPhoto;
  String? receiptPhoto;

  VehicleDetails(
      {this.vehicleNumber,
      this.fuelType,
      this.fillType,
      this.requestedLitres,
      this.approvedLitres,
      this.givenLitres,
      this.amount,
      this.driverPhoto,
      this.receiptPhoto});

  VehicleDetails.fromJson(Map<String, dynamic> json) {
    vehicleNumber = json['vehicleNumber'] ?? "";
    fuelType = json['fuelType'] ?? "";
    fillType = json['fillType'] ?? "";
    requestedLitres = json['requestedLitres'] ?? 0.0;
    approvedLitres = json['approvedLitres'] ?? 0.0;
    givenLitres = json['givenLitres'] ?? 0.0;
    amount = json['amount'] ?? 0.0;
    driverPhoto = json['driverPhoto'] ?? "";
    receiptPhoto = json['receiptPhoto'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['vehicleNumber'] = this.vehicleNumber;
    data['fuelType'] = this.fuelType;
    data['fillType'] = this.fillType;
    data['requestedLitres'] = this.requestedLitres;
    data['approvedLitres'] = this.approvedLitres;
    data['givenLitres'] = this.givenLitres;
    data['amount'] = this.amount;
    data['driverPhoto'] = this.driverPhoto;
    data['receiptPhoto'] = this.receiptPhoto;
    return data;
  }
}
