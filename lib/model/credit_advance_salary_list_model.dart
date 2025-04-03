class AdvanceSalaryListModel {
  int? id;
  String? userName;
  int? userId;
  double? requestedAmount;
  String? requestedDate;
  String? purpose;
  String? status;
  String? remarks;

  AdvanceSalaryListModel(
      {this.id,
      this.userName,
      this.userId,
      this.requestedAmount,
      this.requestedDate,
      this.purpose,
      this.status,
      this.remarks});

  AdvanceSalaryListModel.fromJson(Map<String, dynamic> json) {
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
    data['requestedAmount'] = this.requestedAmount;
    data['requestedDate'] = this.requestedDate;
    data['purpose'] = this.purpose;
    data['status'] = this.status;
    data['remarks'] = this.remarks;
    return data;
  }
}
