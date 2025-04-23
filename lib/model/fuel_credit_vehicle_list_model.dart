// class FuelCreditVehicleListModel {
//   String id;
//   String driverFullName;
//   String vehicleNumber;
//   String? fuelType;
//   String? fillType;
//   String createdBy;
//   String createdByEmailId;
//   String customerId;
//   String requestedLiters;
//   bool fullTank;

//   int? creditId;
//   double? amount;

//   FuelCreditVehicleListModel({
//     required this.id,
//     required this.driverFullName,
//     required this.vehicleNumber,
//     this.fuelType,
//     this.fillType,
//     required this.createdBy,
//     required this.createdByEmailId,
//     required this.customerId,
//     required this.requestedLiters,
//     required this.fullTank,
//     required this.creditId,
//     this.amount,
//   });

//   // Factory method to create a Vehicle from a Map
//   factory FuelCreditVehicleListModel.fromMap(Map<String, dynamic> map) {
//     return FuelCreditVehicleListModel(
//       id: map["id"] ?? "",
//       driverFullName: map["driverFullName"] ?? "",
//       vehicleNumber: map["vehicleNumber"] ?? "",
//       fuelType: map["fuelType"],
//       fillType: map["fillType"],
//       creditId: map["creditId"] ?? 0,
//       createdBy: map["createdBy"] ?? "",
//       createdByEmailId: map["createdByEmailId"] ?? "",
//       customerId: map["customerId"] ?? "",
//       requestedLiters: map["requestedLiters"] ?? "",
//       fullTank: map["fullTank"] ?? false,
//       amount: map["amount"] != null ? (map["amount"] as num).toDouble() : null,
//     );
//   }

//   // Convert a Vehicle to a Map
//   Map<String, dynamic> toJson() {
//     return {
//       "driverFullName": driverFullName,
//       "vehicleNumber": vehicleNumber,
//       "fuelType": fuelType,
//       "fillType": fillType,
//       "creditId": creditId,
//       "createdBy": createdBy,
//       "createdByEmailId": createdByEmailId,
//       "customerId": customerId,
//       "requestedLiters": requestedLiters,
//       "amount": amount,
//     };
//   }

//   // Convert a Vehicle to a Map
//   Map<String, dynamic> toMap() {
//     return {
//       "driverFullName": driverFullName,
//       "vehicleNumber": vehicleNumber,
//       "fuelType": fuelType,
//       "fillType": fillType,
//       "createdBy": createdBy,
//       "createdByEmailId": createdByEmailId,
//       "customerId": customerId,
//       "requestedLiters": requestedLiters,
//       "amount": amount,
//     };
//   }

//   @override
//   String toString() {
//     return 'Vehicle(id : $id, driverFullName: $driverFullName, vehicleNumber: $vehicleNumber, fuelType: $fuelType, fillType: $fillType, createdBy: $createdBy, createdByEmailId: $createdByEmailId, customerId: $customerId, requestedLiters: $requestedLiters, fullTank: $fullTank, amount: $amount)';
//   }
// }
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
  int? creditId;
  double? price;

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
    required this.creditId,
    this.price,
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
      createdBy: map["createdBy"] ?? "",
      createdByEmailId: map["createdByEmailId"] ?? "",
      customerId: map["customerId"] ?? "",
      requestedLiters: map["requestedLiters"] ?? "",
      fullTank: map["fullTank"] ?? false,
      price: map["price"] ?? 0.0,
    );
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
      "createdBy": createdBy,
      "createdByEmailId": createdByEmailId,
      "customerId": customerId,
      "requestedLiters": requestedLiters,
      "fullTank": fullTank,
      "price": price,
    };
  }

  Map<String, dynamic> toJarJson() {
    return {
      "id": id,
      "recipientName": driverFullName,
      "fuelType": fuelType,
      "fillType": fillType,
      "creditId": creditId,
      "createdBy": createdBy,
      "createdByEmailId": createdByEmailId,
      "customerId": customerId,
      "requestedLiters": requestedLiters,
      "fullTank": fullTank,
      "price": price,
    };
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
      "price": price,
    };
  }

  Map<String, dynamic> toJarMap() {
    return {
      "recipientName": driverFullName,
      "fuelType": fuelType,
      "fillType": fillType,
      "createdBy": createdBy,
      "createdByEmailId": createdByEmailId,
      "customerId": customerId,
      "requestedLiters": requestedLiters,
      "fullTank": fullTank,
      "price": price,
    };
  }

  // CopyWith method to create a modified copy of the object
  FuelCreditVehicleListModel copyWith({
    String? id,
    String? driverFullName,
    String? vehicleNumber,
    String? fuelType,
    String? fillType,
    String? createdBy,
    String? createdByEmailId,
    String? customerId,
    String? requestedLiters,
    bool? fullTank,
    int? creditId,
    double? price,
  }) {
    return FuelCreditVehicleListModel(
      id: id ?? this.id,
      driverFullName: driverFullName ?? this.driverFullName,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      fuelType: fuelType ?? this.fuelType,
      fillType: fillType ?? this.fillType,
      createdBy: createdBy ?? this.createdBy,
      createdByEmailId: createdByEmailId ?? this.createdByEmailId,
      customerId: customerId ?? this.customerId,
      requestedLiters: requestedLiters ?? this.requestedLiters,
      fullTank: fullTank ?? this.fullTank,
      creditId: creditId ?? this.creditId,
      price: price ?? this.price,
    );
  }

  @override
  String toString() {
    return 'Vehicle(id : $id, driverFullName: $driverFullName, vehicleNumber: $vehicleNumber, fuelType: $fuelType, fillType: $fillType, createdBy: $createdBy, createdByEmailId: $createdByEmailId, customerId: $customerId, requestedLiters: $requestedLiters, fullTank: $fullTank, price: $price)';
  }

  FuelCreditVehicleListModel copy() {
    return FuelCreditVehicleListModel(
      id: id,
      driverFullName: driverFullName,
      vehicleNumber: vehicleNumber,
      fuelType: fuelType,
      fillType: fillType,
      createdBy: createdBy,
      creditId: creditId,
      createdByEmailId: createdByEmailId,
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
        other.createdBy == createdBy &&
        other.creditId == creditId &&
        other.createdByEmailId == createdByEmailId &&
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
        createdBy,
        creditId,
        createdByEmailId,
        customerId,
        requestedLiters,
        fullTank,
        price,
      );
}
