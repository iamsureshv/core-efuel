class FuelCreditVehicleListModel {
  String id;
  String driverFullName;
  String vehicleNumber;
  String? fuelType;
  String? fillType;
  int createdByUserId;
  int assignedToUserId;
  int customerId;
  double? requestedLiters;
  bool fullTank;
  int? creditId;
  double? price;
  int? petrolPumpId;

  FuelCreditVehicleListModel({
    required this.id,
    required this.driverFullName,
    required this.vehicleNumber,
    this.fuelType,
    this.fillType,
    required this.createdByUserId,
    required this.assignedToUserId,
    required this.customerId,
    required this.requestedLiters,
    required this.fullTank,
    required this.creditId,
    this.price,
    this.petrolPumpId,
  });

  // Factory method to create a Vehicle from a Map
  factory FuelCreditVehicleListModel.fromMap(Map<String, dynamic> map) {
    return FuelCreditVehicleListModel(
        id: map["id"] ?? "",
        driverFullName: map["driverFullName"] ?? "",
        vehicleNumber: map["vehicleNumber"] ?? "",
        fuelType: map["fuelType"],
        fillType: map["fillType"],
        creditId: map["creditId"] ?? 0,
        createdByUserId: map["createdByUserId"] ?? 0,
        assignedToUserId: map["assignedToUserId"] ?? 0,
        customerId: map["customerId"] ?? 0,
        requestedLiters: map["requestedLiters"] ?? 0.0,
        fullTank: map["fullTank"] ?? false,
        price: map["price"] ?? 0.0,
        petrolPumpId: map['petrolPumpId'] ?? 0);
  }

  // Convert a Vehicle to a Map
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "driverFullName": driverFullName,
      "vehicleNumber": vehicleNumber,
      "fuelType": fuelType,
      "fillType": fillType,
      "creditId": creditId,
      "createdByUserId": createdByUserId,
      "assignedToUserId": assignedToUserId,
      "customerId": customerId,
      "requestedLiters": requestedLiters,
      "fullTank": fullTank,
      "price": price,
      "petrolPumpId": petrolPumpId
    };
  }

  Map<String, dynamic> toJarJson() {
    return {
      "id": id,
      "recipientName": driverFullName,
      "fuelType": fuelType,
      "fillType": fillType,
      "creditId": creditId,
      "createdByUserId": createdByUserId,
      "assignedToUserId": assignedToUserId,
      "customerId": customerId,
      "requestedLiters": requestedLiters,
      "fullTank": fullTank,
      "price": price,
      "petrolPumpId": petrolPumpId
    };
  }

  // Convert a Vehicle to a Map
  Map<String, dynamic> toMap() {
    return {
      "driverFullName": driverFullName,
      "vehicleNumber": vehicleNumber,
      "fuelType": fuelType,
      "fillType": fillType,
      "createdByUserId": createdByUserId,
      "assignedToUserId": assignedToUserId,
      "customerId": customerId,
      "requestedLiters": requestedLiters,
      "fullTank": fullTank,
      "price": price,
      "petrolPumpId": petrolPumpId,
    };
  }

  Map<String, dynamic> toJarMap() {
    return {
      "recipientName": driverFullName,
      "fuelType": fuelType,
      "fillType": fillType,
      "createdByUserId": createdByUserId,
      "assignedToUserId": assignedToUserId,
      "customerId": customerId,
      "requestedLiters": requestedLiters,
      "fullTank": fullTank,
      "price": price,
      "petrolPumpId": petrolPumpId
    };
  }

  // CopyWith method to create a modified copy of the object
  FuelCreditVehicleListModel copyWith(
      {String? id,
      String? driverFullName,
      String? vehicleNumber,
      String? fuelType,
      String? fillType,
      int? createdByUserId,
      int? assignedToUserId,
      int? customerId,
      double? requestedLiters,
      bool? fullTank,
      int? creditId,
      double? price,
      int? petrolPumpId}) {
    return FuelCreditVehicleListModel(
        id: id ?? this.id,
        driverFullName: driverFullName ?? this.driverFullName,
        vehicleNumber: vehicleNumber ?? this.vehicleNumber,
        fuelType: fuelType ?? this.fuelType,
        fillType: fillType ?? this.fillType,
        createdByUserId: createdByUserId ?? this.createdByUserId,
        assignedToUserId: assignedToUserId ?? this.assignedToUserId,
        customerId: customerId ?? this.customerId,
        requestedLiters: requestedLiters ?? this.requestedLiters,
        fullTank: fullTank ?? this.fullTank,
        creditId: creditId ?? this.creditId,
        price: price ?? this.price,
        petrolPumpId: petrolPumpId ?? this.petrolPumpId);
  }

  @override
  String toString() {
    return 'Vehicle(id : $id, driverFullName: $driverFullName, vehicleNumber: $vehicleNumber, fuelType: $fuelType, fillType: $fillType,  createdByUserId: $createdByUserId,assignedToUserId:$assignedToUserId, customerId: $customerId, requestedLiters: $requestedLiters, fullTank: $fullTank, price: $price,petrolPumpId:$petrolPumpId)';
  }

  FuelCreditVehicleListModel copy() {
    return FuelCreditVehicleListModel(
      id: id,
      driverFullName: driverFullName,
      vehicleNumber: vehicleNumber,
      fuelType: fuelType,
      fillType: fillType,
      creditId: creditId,
      createdByUserId: createdByUserId,
      assignedToUserId: assignedToUserId,
      customerId: customerId,
      requestedLiters: requestedLiters,
      fullTank: fullTank,
      price: price,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FuelCreditVehicleListModel &&
        other.id == id &&
        other.driverFullName == driverFullName &&
        other.vehicleNumber == vehicleNumber &&
        other.fuelType == fuelType &&
        other.fillType == fillType &&
        other.creditId == creditId &&
        other.createdByUserId == createdByUserId &&
        other.assignedToUserId == assignedToUserId &&
        other.customerId == customerId &&
        other.requestedLiters == requestedLiters &&
        other.fullTank == fullTank &&
        other.price == price;
  }

  @override
  int get hashCode => Object.hash(
        id,
        driverFullName,
        vehicleNumber,
        fuelType,
        fillType,
        creditId,
        createdByUserId,
        assignedToUserId,
        customerId,
        requestedLiters,
        fullTank,
        price,
      );
}
