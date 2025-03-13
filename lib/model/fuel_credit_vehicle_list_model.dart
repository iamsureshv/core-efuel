class FuelCreditVehicleListModel {
  String id;
  String driverFullName;
  String vehicleNumber;
  String? fuelType;
  String? fillType;
  String createdBy;
  String createdByEmailId;
  String customerId;
  String requestedLiters;
  bool fullTank;
  double? amount;

  FuelCreditVehicleListModel({
    required this.id,
    required this.driverFullName,
    required this.vehicleNumber,
    this.fuelType,
    this.fillType,
    required this.createdBy,
    required this.createdByEmailId,
    required this.customerId,
    required this.requestedLiters,
    required this.fullTank,
    this.amount,
  });

  // Factory method to create a Vehicle from a Map
  factory FuelCreditVehicleListModel.fromMap(Map<String, dynamic> map) {
    return FuelCreditVehicleListModel(
      id: map["id"] ?? "",
      driverFullName: map["driverFullName"] ?? "",
      vehicleNumber: map["vehicleNumber"] ?? "",
      fuelType: map["fuelType"],
      fillType: map["fillType"],
      createdBy: map["createdBy"] ?? "",
      createdByEmailId: map["createdByEmailId"] ?? "",
      customerId: map["customerId"] ?? "",
      requestedLiters: map["requestedLiters"] ?? "",
      fullTank: map["fullTank"] ?? false,
      amount: map["amount"] != null ? (map["amount"] as num).toDouble() : null,
    );
  }

  // Convert a Vehicle to a Map
  Map<String, dynamic> toMap() {
    return {
      "driverFullName": driverFullName,
      "vehicleNumber": vehicleNumber,
      "fuelType": fuelType,
      "fillType": fillType,
      "createdBy": createdBy,
      "createdByEmailId": createdByEmailId,
      "customerId": customerId,
      "requestedLiters": requestedLiters,
      "fullTank": fullTank,
      "amount": amount,
    };
  }

  @override
  String toString() {
    return 'Vehicle(id : $id, driverFullName: $driverFullName, vehicleNumber: $vehicleNumber, fuelType: $fuelType, fillType: $fillType, createdBy: $createdBy, createdByEmailId: $createdByEmailId, customerId: $customerId, requestedLiters: $requestedLiters, fullTank: $fullTank, amount: $amount)';
  }
}
