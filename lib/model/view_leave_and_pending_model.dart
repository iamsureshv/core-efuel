class ViewLeaveAndPendingModel {
  int? leaveId;
  String? type;
  String? startTime;
  String? endTime;
  String? purpose;
  String? remarks;
  String? status;

  ViewLeaveAndPendingModel(
      {this.leaveId,
      this.type,
      this.startTime,
      this.endTime,
      this.remarks,
      this.purpose,
      this.status});

  ViewLeaveAndPendingModel.fromJson(Map<String, dynamic> json) {
    leaveId = json['leaveId'] ?? 0;
    type = json['type'] ?? "";
    startTime = json['startTime'] ?? "";
    endTime = json['endTime'] ?? "";
    remarks = json['remarks'] ?? "";
    purpose = json['purpose'] ?? "";
    status = json['status'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['leaveId'] = this.leaveId;
    data['type'] = this.type;
    data['remarks'] = this.remarks;
    data['startTime'] = this.startTime;
    data['endTime'] = this.endTime;
    data['purpose'] = this.purpose;
    data['status'] = this.status;
    return data;
  }
}
