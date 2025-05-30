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
  final int id;
  final String fuelType;
  final double price;
  final int petrolPumpId;
  final String status;
  final String remark;

  FuelApprovalModel({
    required this.id,
    required this.fuelType,
    required this.price,
    required this.petrolPumpId,
    required this.status,
    required this.remark,
  });

  factory FuelApprovalModel.fromJson(Map<String, dynamic> json) {
    return FuelApprovalModel(
      id: json['id'],
      fuelType: json['fuelType'],
      price: (json['price'] as num).toDouble(),
      petrolPumpId: json['petrolPumpId'],
      status: json['status'],
      remark: json['remark'],
    );
  }
}



// class PendingApprovalListModel {
//   List<PendingLeaves>? pendingLeaves;
//   List<PendingFuelApprovals>? pendingFuelApprovals;

//   PendingApprovalListModel({this.pendingLeaves, this.pendingFuelApprovals});

//   PendingApprovalListModel.fromJson(Map<String, dynamic> json) {
//     if (json['pendingLeaves'] != null) {
//       pendingLeaves = <PendingLeaves>[];
//       json['pendingLeaves'].forEach((v) {
//         pendingLeaves!.add(new PendingLeaves.fromJson(v));
//       });
//     }
//     if (json['pendingFuelApprovals'] != null) {
//       pendingFuelApprovals = <PendingFuelApprovals>[];
//       json['pendingFuelApprovals'].forEach((v) {
//         pendingFuelApprovals!.add(new PendingFuelApprovals.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     if (this.pendingLeaves != null) {
//       data['pendingLeaves'] =
//           this.pendingLeaves!.map((v) => v.toJson()).toList();
//     }
//     if (this.pendingFuelApprovals != null) {
//       data['pendingFuelApprovals'] =
//           this.pendingFuelApprovals!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class PendingLeaves {
//   int? leaveId;
//   String? type;
//   String? startTime;
//   String? endTime;
//   String? purpose;
//   String? status;
//   String? employeeName;
//   String? role;

//   PendingLeaves(
//       {this.leaveId,
//       this.type,
//       this.startTime,
//       this.endTime,
//       this.purpose,
//       this.status,
//       this.employeeName,
//       this.role});

//   PendingLeaves.fromJson(Map<String, dynamic> json) {
//     leaveId = json['leaveId'];
//     type = json['type'];
//     startTime = json['startTime'];
//     endTime = json['endTime'];
//     purpose = json['purpose'];
//     status = json['status'];
//     employeeName = json['employeeName'];
//     role = json['role'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['leaveId'] = this.leaveId;
//     data['type'] = this.type;
//     data['startTime'] = this.startTime;
//     data['endTime'] = this.endTime;
//     data['purpose'] = this.purpose;
//     data['status'] = this.status;
//     data['employeeName'] = this.employeeName;
//     data['role'] = this.role;
//     return data;
//   }
// }

// class PendingFuelApprovals {
//   int? id;
//   String? fuelType;
//   double? price;
//   int? petrolPumpId;
//   String? status;
//   String? remark;

//   PendingFuelApprovals(
//       {this.id,
//       this.fuelType,
//       this.price,
//       this.petrolPumpId,
//       this.status,
//       this.remark});

//   PendingFuelApprovals.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     fuelType = json['fuelType'];
//     price = json['price'];
//     petrolPumpId = json['petrolPumpId'];
//     status = json['status'];
//     remark = json['remark'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['fuelType'] = this.fuelType;
//     data['price'] = this.price;
//     data['petrolPumpId'] = this.petrolPumpId;
//     data['status'] = this.status;
//     data['remark'] = this.remark;
//     return data;
//   }
// }

// // class PendingApprovalListModel {
// //   int? leaveId;
// //   String? type;
// //   String? startTime;
// //   String? endTime;
// //   String? purpose;
// //   String? status;
// //   String? employeeName;
// //   String? role;

// //   PendingApprovalListModel(
// //       {this.leaveId,
// //       this.type,
// //       this.startTime,
// //       this.endTime,
// //       this.purpose,
// //       this.status,
// //       this.employeeName,
// //       this.role});

// //   PendingApprovalListModel.fromJson(Map<String, dynamic> json) {
// //     leaveId = json['leaveId'] ?? 0;
// //     type = json['type'] ?? "";
// //     startTime = json['startTime'] ?? "";
// //     endTime = json['endTime'] ?? "";
// //     purpose = json['purpose'] ?? "";
// //     status = json['status'] ?? "";
// //     employeeName = json['employeeName'] ?? "";
// //     role = json['role'] ?? "";
// //   }

// //   Map<String, dynamic> toJson() {
// //     final Map<String, dynamic> data = new Map<String, dynamic>();
// //     data['leaveId'] = this.leaveId;
// //     data['type'] = this.type;
// //     data['startTime'] = this.startTime;
// //     data['endTime'] = this.endTime;
// //     data['purpose'] = this.purpose;
// //     data['status'] = this.status;
// //     data['employeeName'] = this.employeeName;
// //     data['role'] = this.role;
// //     return data;
// //   }
// // }
