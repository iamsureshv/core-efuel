class PendingApprovalListModel {
  final List<LeaveModel> pendingLeaves;
  final List<FuelApprovalModel> pendingFuelApprovals;

  PendingApprovalListModel({
    required this.pendingLeaves,
    required this.pendingFuelApprovals,
  });

  factory PendingApprovalListModel.fromJson(Map<String, dynamic> json) {
    return PendingApprovalListModel(
      pendingLeaves: (json['pendingLeaves'] as List)
          .map((e) => LeaveModel.fromJson(e))
          .toList(),
      pendingFuelApprovals: (json['pendingFuelApprovals'] as List)
          .map((e) => FuelApprovalModel.fromJson(e))
          .toList(),
    );
  }
}

class LeaveModel {
  final int leaveId;
  final String type;
  final String startTime;
  final String endTime;
  final String purpose;
  final String status;
  final String employeeName;
  final String role;

  LeaveModel({
    required this.leaveId,
    required this.type,
    required this.startTime,
    required this.endTime,
    required this.purpose,
    required this.status,
    required this.employeeName,
    required this.role,
  });

  factory LeaveModel.fromJson(Map<String, dynamic> json) {
    return LeaveModel(
      leaveId: json['leaveId'],
      type: json['type'],
      startTime: json['startTime'],
      endTime: json['endTime'],
      purpose: json['purpose'],
      status: json['status'],
      employeeName: json['employeeName'],
      role: json['role'],
    );
  }
}

class FuelApprovalModel {
  int? id;
  String? fuelType;
  double? price;
  int? petrolPumpId;
  String? status;
  String? remark;
  String? createdBy;
  String? date;

  FuelApprovalModel(
      {this.id,
      this.fuelType,
      this.price,
      this.petrolPumpId,
      this.status,
      this.remark,
      this.createdBy,
      this.date});

  FuelApprovalModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fuelType = json['fuelType'];
    price = json['price'];
    petrolPumpId = json['petrolPumpId'];
    status = json['status'];
    remark = json['remark'];
    createdBy = json['createdBy'];
    date = json['date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fuelType'] = this.fuelType;
    data['price'] = this.price;
    data['petrolPumpId'] = this.petrolPumpId;
    data['status'] = this.status;
    data['remark'] = this.remark;
    data['createdBy'] = this.createdBy;
    data['date'] = this.date;
    return data;
  }
}

// class FuelApprovalModel {
//   final int id;
//   final String fuelType;
//   final double price;
//   final int petrolPumpId;
//   final String status;
//   final String remark;
//   createdBy

//   FuelApprovalModel({
//     required this.id,
//     required this.fuelType,
//     required this.price,
//     required this.petrolPumpId,
//     required this.status,
//     required this.remark,
//   });

//   factory FuelApprovalModel.fromJson(Map<String, dynamic> json) {
//     return FuelApprovalModel(
//       id: json['id'],
//       fuelType: json['fuelType'],
//       price: (json['price'] as num).toDouble(),
//       petrolPumpId: json['petrolPumpId'],
//       status: json['status'],
//       remark: json['remark'],
//     );
//   }
// }
