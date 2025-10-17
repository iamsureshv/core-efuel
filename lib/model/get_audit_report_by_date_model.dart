class GetAuditByDateReportModel {
  AuditReportData? auditData;
  String? status;
  Datemonthlist? datemonthlist;
  String? message;

  GetAuditByDateReportModel(
      {this.auditData, this.status, this.datemonthlist, this.message});

  GetAuditByDateReportModel.fromJson(Map<String, dynamic> json) {
    auditData = json['audit_data'] != null
        ? new AuditReportData.fromJson(json['audit_data'])
        : null;
    status = json['status'];
    datemonthlist = json['datemonthlist'] != null
        ? new Datemonthlist.fromJson(json['datemonthlist'])
        : null;
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.auditData != null) {
      data['audit_data'] = this.auditData!.toJson();
    }
    data['status'] = this.status;
    if (this.datemonthlist != null) {
      data['datemonthlist'] = this.datemonthlist!.toJson();
    }
    data['message'] = this.message;
    return data;
  }
}

class AuditReportData {
  int? id;
  String? reportName;
  int? petrolPumpId;

  AuditReportData({this.id, this.reportName, this.petrolPumpId});

  AuditReportData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    reportName = json['reportName'];
    petrolPumpId = json['petrolPumpId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['reportName'] = this.reportName;
    data['petrolPumpId'] = this.petrolPumpId;
    return data;
  }
}

class Datemonthlist {
  String? month;
  List<DateList>? dateList;

  Datemonthlist({this.month, this.dateList});

  Datemonthlist.fromJson(Map<String, dynamic> json) {
    month = json['month'];
    if (json['date_list'] != null) {
      dateList = <DateList>[];
      json['date_list'].forEach((v) {
        dateList!.add(new DateList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['month'] = this.month;
    if (this.dateList != null) {
      data['date_list'] = this.dateList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DateList {
  String? date;

  DateList({this.date});

  DateList.fromJson(Map<String, dynamic> json) {
    date = json['date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['date'] = this.date;
    return data;
  }
}

// class GetAuditByDateReportModel {
//   String? status;
//   DateMonthList? dateList;
//   String? message;
//   AuditData? auditData;

//   GetAuditByDateReportModel(
//       {this.status, this.dateList, this.message, this.auditData});

//   GetAuditByDateReportModel.fromJson(Map<String, dynamic> json) {
//     status = json['status'];
//     dateList = json['date_list'] != null
//         ? new DateMonthList.fromJson(json['date_list'])
//         : null;
//     message = json['message'];
//     auditData = json['audit_data'] != null
//         ? new AuditData.fromJson(json['audit_data'])
//         : null;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['status'] = this.status;
//     if (this.dateList != null) {
//       data['date_list'] = this.dateList!.toJson();
//     }
//     data['message'] = this.message;
//     if (this.auditData != null) {
//       data['audit_data'] = this.auditData!.toJson();
//     }
//     return data;
//   }
// }

// class DateMonthList {
//   String? month;
//   List<DateList>? dateList;

//   DateMonthList({this.month, this.dateList});

//   DateMonthList.fromJson(Map<String, dynamic> json) {
//     month = json['month'];
//     if (json['date_list'] != null) {
//       dateList = <DateList>[];
//       json['date_list'].forEach((v) {
//         dateList!.add(new DateList.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['month'] = this.month;
//     if (this.dateList != null) {
//       data['date_list'] = this.dateList!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class DateList {
//   String? date;

//   DateList({this.date});

//   DateList.fromJson(Map<String, dynamic> json) {
//     date = json['date'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['date'] = this.date;
//     return data;
//   }
// }

// class AuditData {
//   int? id;
//   String? reportName;
//   int? petrolPumpId;

//   AuditData({this.id, this.reportName, this.petrolPumpId});

//   AuditData.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     reportName = json['reportName'];
//     petrolPumpId = json['petrolPumpId'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['reportName'] = this.reportName;
//     data['petrolPumpId'] = this.petrolPumpId;
//     return data;
//   }
// }


// // class GetAuditByDateReportModel {
// //   String? month;
// //   List<DateList>? dateList;

// //   GetAuditByDateReportModel({this.month, this.dateList});

// //   GetAuditByDateReportModel.fromJson(Map<String, dynamic> json) {
// //     month = json['month'];
// //     if (json['date_list'] != null) {
// //       dateList = <DateList>[];
// //       json['date_list'].forEach((v) {
// //         dateList!.add(new DateList.fromJson(v));
// //       });
// //     }
// //   }

// //   Map<String, dynamic> toJson() {
// //     final Map<String, dynamic> data = new Map<String, dynamic>();
// //     data['month'] = this.month;
// //     if (this.dateList != null) {
// //       data['date_list'] = this.dateList!.map((v) => v.toJson()).toList();
// //     }
// //     return data;
// //   }
// // }

// // class DateList {
// //   String? date;

// //   DateList({this.date});

// //   DateList.fromJson(Map<String, dynamic> json) {
// //     date = json['date'];
// //   }

// //   Map<String, dynamic> toJson() {
// //     final Map<String, dynamic> data = new Map<String, dynamic>();
// //     data['date'] = this.date;
// //     return data;
// //   }
// // }