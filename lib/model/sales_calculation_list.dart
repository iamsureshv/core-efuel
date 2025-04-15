class SaleCalculationListModel {
  AllDateWithMonths? allDateWithMonth;

  SaleCalculationListModel({this.allDateWithMonth});

  SaleCalculationListModel.fromJson(Map<String, dynamic> json) {
    allDateWithMonth = json['all_date_with_month'] != null
        ? new AllDateWithMonths.fromJson(json['all_date_with_month'])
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

class AllDateWithMonths {
  String? month;
  List<DateLists>? dateList;

  AllDateWithMonths({this.month, this.dateList});

  AllDateWithMonths.fromJson(Map<String, dynamic> json) {
    month = json['month'];
    if (json['date_list'] != null) {
      dateList = <DateLists>[];
      json['date_list'].forEach((v) {
        dateList!.add(new DateLists.fromJson(v));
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

class DateLists {
  String? date;
  String? managerName; // Add this field

  DateLists({this.date, this.managerName});

  DateLists.fromJson(Map<String, dynamic> json) {
    date = json['date'];
    managerName = json['manager_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['date'] = this.date;
    data['manager_name'] = this.managerName;
    return data;
  }
}
