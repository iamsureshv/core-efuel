
class AttendanceReportModel {
  Data? data;
  String? message;
  String? status;

  AttendanceReportModel({this.data, this.message, this.status});

  AttendanceReportModel.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
    message = json['message'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['message'] = this.message;
    data['status'] = this.status;
    return data;
  }
}

class Data {
  String? month;
  List<StatusList>? statusList;
  int? year;
  int? userId;

  Data({this.month, this.statusList, this.year, this.userId});

  Data.fromJson(Map<String, dynamic> json) {
    month = json['month'];
    if (json['statusList'] != null) {
      statusList = <StatusList>[];
      json['statusList'].forEach((v) {
        statusList!.add(new StatusList.fromJson(v));
      });
    }
    year = json['year'];
    userId = json['userId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['month'] = this.month;
    if (this.statusList != null) {
      data['statusList'] = this.statusList!.map((v) => v.toJson()).toList();
    }
    data['year'] = this.year;
    data['userId'] = this.userId;
    return data;
  }
}

class StatusList {
  String? date;
  String? startDate;
  String? endDate;
  String? status;

  StatusList({this.date, this.status , this.endDate , this.startDate});

  StatusList.fromJson(Map<String, dynamic> json) {
    date = json['date'];
    status = json['status'];
    status = json['startDate'];
    status = json['endDate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['date'] = this.date;
    data['status'] = this.status;
    data['startDate'] = this.startDate;
    data['endDate'] = this.endDate;
    return data;
  }
}