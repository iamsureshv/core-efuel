class NonFuleSaleListModel {
  AllDateWithMonth? allDateWithMonth;

  NonFuleSaleListModel({this.allDateWithMonth});

  NonFuleSaleListModel.fromJson(Map<String, dynamic> json) {
    allDateWithMonth = json['all_date_with_month'] != null
        ? new AllDateWithMonth.fromJson(json['all_date_with_month'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.allDateWithMonth != null) {
      data['all_date_with_month'] = this.allDateWithMonth!.toJson();
    }
    return data;
  }
}

class AllDateWithMonth {
  String? month;
  List<DateList>? dateList;

  AllDateWithMonth({this.month, this.dateList});

  AllDateWithMonth.fromJson(Map<String, dynamic> json) {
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