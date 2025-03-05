class PendingApprovalListModel {
  int? leaveId;
  String? type;
  String? startTime;
  String? endTime;
  String? purpose;
  String? status;
  String? employeeName;
  String? role;

  PendingApprovalListModel(
      {this.leaveId,
      this.type,
      this.startTime,
      this.endTime,
      this.purpose,
      this.status,
      this.employeeName,
      this.role});

  PendingApprovalListModel.fromJson(Map<String, dynamic> json) {
    leaveId = json['leaveId'] ?? 0;
    type = json['type'] ?? "";
    startTime = json['startTime'] ?? "";
    endTime = json['endTime'] ?? "";
    purpose = json['purpose'] ?? "";
    status = json['status'] ?? "";
    employeeName = json['employeeName'] ?? "";
    role = json['role'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['leaveId'] = this.leaveId;
    data['type'] = this.type;
    data['startTime'] = this.startTime;
    data['endTime'] = this.endTime;
    data['purpose'] = this.purpose;
    data['status'] = this.status;
    data['employeeName'] = this.employeeName;
    data['role'] = this.role;
    return data;
  }
}
