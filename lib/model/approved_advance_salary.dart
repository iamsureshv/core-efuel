class ApprovedAdvanceSalary {
  List<ApprovedAdvanceSalaryList>? advanceSalaryList;
  String? message;
  String? status;

  ApprovedAdvanceSalary({this.advanceSalaryList, this.message, this.status});

  ApprovedAdvanceSalary.fromJson(Map<String, dynamic> json) {
    if (json['advance_salary_list'] != null) {
      advanceSalaryList = <ApprovedAdvanceSalaryList>[];
      json['advance_salary_list'].forEach((v) {
        advanceSalaryList!.add(new ApprovedAdvanceSalaryList.fromJson(v));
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

class ApprovedAdvanceSalaryList {
  int? id;
  String? userName;
  int? userId;
  int? petrolPumpId;
  double? requestedAmount;
  double? approvedAmount;
  String? requestedDate;
  String? purpose;
  String? status;
  String? remarks;

  ApprovedAdvanceSalaryList(
      {this.id,
      this.userName,
      this.userId,
      this.petrolPumpId,
      this.requestedAmount,
      this.approvedAmount,
      this.requestedDate,
      this.purpose,
      this.status,
      this.remarks});

  ApprovedAdvanceSalaryList.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    userName = json['userName'] ?? "";
    userId = json['userId'] ?? 0;
    petrolPumpId = json['petrolPumpId'] ?? 0;
    requestedAmount = json['requestedAmount'] ?? 0.0;
    approvedAmount = json['approvedAmount'] ?? 0.0;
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
    data['approvedAmount'] = this.approvedAmount;
    data['requestedDate'] = this.requestedDate;
    data['purpose'] = this.purpose;
    data['status'] = this.status;
    data['remarks'] = this.remarks;
    return data;
  }
}
