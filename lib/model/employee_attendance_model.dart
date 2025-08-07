class EmployeeAttendanceModel {
  List<AttendanceList>? attendanceList;
  String? status;
  String? message;

  EmployeeAttendanceModel({this.attendanceList, this.status, this.message});

  EmployeeAttendanceModel.fromJson(Map<String, dynamic> json) {
    if (json['attendance_list'] != null) {
      attendanceList = <AttendanceList>[];
      json['attendance_list'].forEach((v) {
        attendanceList!.add(new AttendanceList.fromJson(v));
      });
    }
    status = json['status'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.attendanceList != null) {
      data['attendance_list'] =
          this.attendanceList!.map((v) => v.toJson()).toList();
    }
    data['status'] = this.status;
    data['message'] = this.message;
    return data;
  }
}

class AttendanceList {
  int? id;
  String? status;
  String? startDate;
  String? endDate;
  String? date;

  AttendanceList(
      {this.id, this.status, this.startDate, this.endDate, this.date});

  AttendanceList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    status = json['status'];
    startDate = json['startDate'];
    endDate = json['endDate'];
    date = json['date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['status'] = this.status;
    data['startDate'] = this.startDate;
    data['endDate'] = this.endDate;
    data['date'] = this.date;
    return data;
  }
}