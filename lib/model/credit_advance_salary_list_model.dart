// class AdvanceSalaryListModel {
//   int? id;
//   String? userName;
//   int? userId;
//   double? requestedAmount;
//   String? requestedDate;
//   String? purpose;
//   String? status;
//   String? remarks;

//   AdvanceSalaryListModel(
//       {this.id,
//       this.userName,
//       this.userId,
//       this.requestedAmount,
//       this.requestedDate,
//       this.purpose,
//       this.status,
//       this.remarks});

//   AdvanceSalaryListModel.fromJson(Map<String, dynamic> json) {
//     id = json['id'] ?? 0;
//     userName = json['userName'] ?? "";
//     userId = json['userId'] ?? 0;
//     requestedAmount = json['requestedAmount'] ?? 0.0;
//     requestedDate = json['requestedDate'] ?? "";
//     purpose = json['purpose'] ?? "";
//     status = json['status'] ?? "";
//     remarks = json['remarks'] ?? "";
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['userName'] = this.userName;
//     data['userId'] = this.userId;
//     data['requestedAmount'] = this.requestedAmount;
//     data['requestedDate'] = this.requestedDate;
//     data['purpose'] = this.purpose;
//     data['status'] = this.status;
//     data['remarks'] = this.remarks;
//     return data;
//   }
// // }
// class AdvanceSalaryListModel {
//   List<Data>? data;
//   String? message;
//   String? status;

//   AdvanceSalaryListModel({this.data, this.message, this.status});

//   AdvanceSalaryListModel.fromJson(Map<String, dynamic> json) {
//     if (json['data'] != null) {
//       data = <Data>[];
//       json['data'].forEach((v) {
//         data!.add(new Data.fromJson(v));
//       });
//     }
//     message = json['message'];
//     status = json['status'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     if (this.data != null) {
//       data['data'] = this.data!.map((v) => v.toJson()).toList();
//     }
//     data['message'] = this.message;
//     data['status'] = this.status;
//     return data;
//   }
// }

// class Data {
//   int? id;
//   String? userName;
//   int? userId;
//   int? petrolPumpId;
//   int? requestedAmount;
//   String? requestedDate;
//   String? purpose;
//   String? status;
//   String? remarks;

//   Data(
//       {this.id,
//       this.userName,
//       this.userId,
//       this.petrolPumpId,
//       this.requestedAmount,
//       this.requestedDate,
//       this.purpose,
//       this.status,
//       this.remarks});

//   Data.fromJson(Map<String, dynamic> json) {
//     // id = json['id'];
//     // userName = json['userName'];
//     // userId = json['userId'];
//     // petrolPumpId = json['petrolPumpId'];
//     // requestedAmount = json['requestedAmount'];
//     // requestedDate = json['requestedDate'];
//     // purpose = json['purpose'];
//     // status = json['status'];
//     // remarks = json['remarks'];

//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['userName'] = this.userName;
//     data['userId'] = this.userId;
//     data['petrolPumpId'] = this.petrolPumpId;
//     data['requestedAmount'] = this.requestedAmount;
//     data['requestedDate'] = this.requestedDate;
//     data['purpose'] = this.purpose;
//     data['status'] = this.status;
//     data['remarks'] = this.remarks;
//     return data;
//   }
// }

class AdvanceSalaryListModel {
  List<AdvanceSalaryList>? advanceSalaryList;
  String? message;
  String? status;

  AdvanceSalaryListModel({this.advanceSalaryList, this.message, this.status});

  AdvanceSalaryListModel.fromJson(Map<String, dynamic> json) {
    if (json['advance_salary_list'] != null) {
      advanceSalaryList = <AdvanceSalaryList>[];
      json['advance_salary_list'].forEach((v) {
        advanceSalaryList!.add(new AdvanceSalaryList.fromJson(v));
      });
    }
    message = json['message'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.advanceSalaryList != null) {
      data['advance_salary_list'] =
          this.advanceSalaryList!.map((v) => v.toJson()).toList();
    }
    data['message'] = this.message;
    data['status'] = this.status;
    return data;
  }
}

class AdvanceSalaryList {
  int? id;
  String? userName;
  int? userId;
  int? petrolPumpId;
  double? requestedAmount;
  String? requestedDate;
  String? purpose;
  String? status;
  String? remarks;

  AdvanceSalaryList(
      {this.id,
      this.userName,
      this.userId,
      this.petrolPumpId,
      this.requestedAmount,
      this.requestedDate,
      this.purpose,
      this.status,
      this.remarks});

  AdvanceSalaryList.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    userName = json['userName'] ?? "";
    userId = json['userId'] ?? 0;
    requestedAmount = json['requestedAmount'] ?? 0.0;
    requestedDate = json['requestedDate'] ?? "";
    purpose = json['purpose'] ?? "";
    status = json['status'] ?? "";
    remarks = json['remarks'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['userName'] = this.userName;
    data['userId'] = this.userId;
    data['petrolPumpId'] = this.petrolPumpId;
    data['requestedAmount'] = this.requestedAmount;
    data['requestedDate'] = this.requestedDate;
    data['purpose'] = this.purpose;
    data['status'] = this.status;
    data['remarks'] = this.remarks;
    return data;
  }
}
