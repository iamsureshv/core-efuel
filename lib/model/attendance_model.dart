class AttendancesModel {
  int? id;
  String? status;
  String? startDate;
  String? endDate;

  AttendancesModel({this.id, this.status, this.startDate, this.endDate});

  AttendancesModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    status = json['status'] ?? "";
    startDate = json['startDate'] ?? "";
    endDate = json['endDate'] ?? "";
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'startDate': startDate,
      'endDate': endDate,
    };
  }
}
