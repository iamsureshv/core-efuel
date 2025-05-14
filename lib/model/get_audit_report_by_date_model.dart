class GetAuditByDateReportModel {
  String? month;
  List<DateList>? dateList;

  GetAuditByDateReportModel({this.month, this.dateList});

  GetAuditByDateReportModel.fromJson(Map<String, dynamic> json) {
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