class DailySalesRegisterListModel {
  /// A dynamic map of month name (e.g. "APRIL 2025") to a list of density entries
  Map<String, List<DensityEntry>> dataByMonth = {};

  DailySalesRegisterListModel();

  /// Factory constructor to create a DensityList from JSON
  factory DailySalesRegisterListModel.fromJson(Map<String, dynamic> json) {
    final list = DailySalesRegisterListModel();
    json.forEach((month, entries) {
      if (entries is List) {
        list.dataByMonth[month] =
            entries.map((e) => DensityEntry.fromJson(e)).toList();
      }
    });
    return list;
  }

  /// Convert back to JSON
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    dataByMonth.forEach((month, entries) {
      json[month] = entries.map((e) => e.toJson()).toList();
    });
    return json;
  }

  /// Optional: Get all month keys
  List<String> getMonths() => dataByMonth.keys.toList();

  /// Optional: Get entries for a specific month
  List<DensityEntry>? getEntries(String month) => dataByMonth[month];
}

class DensityEntry {
  final int? salesCalculationId;
  final String? date;
  final String? user;
  final double? openingBalance;
  final double? closingBalance;
  final String? status;
  final String? rejectedRemark;

  DensityEntry(
      {this.salesCalculationId,
      this.date,
      this.user,
      this.openingBalance,
      this.closingBalance,
      this.status,
      this.rejectedRemark});

  factory DensityEntry.fromJson(Map<String, dynamic> json) {
    return DensityEntry(
      salesCalculationId: json["salesCalculationId"],
      date: json["date"],
      user: json["user"],
      openingBalance: json['openingBalance'],
      closingBalance: json['closingBalance'],
      status: json["status"],
      rejectedRemark: json["rejectedRemark"],
    );
  }

  Map<String, dynamic> toJson() => {
        "salesCalculationId": salesCalculationId,
        "date": date,
        "user": user,
        "openingBalance": openingBalance,
        "closingBalance": closingBalance,
        "status": status,
        "rejectedRemark": rejectedRemark
      };
}



// class DailySalesRegisterListModel {
//   AllDateWithMonth? allDateWithMonth;

//   DailySalesRegisterListModel({this.allDateWithMonth});

//   DailySalesRegisterListModel.fromJson(Map<String, dynamic> json) {
//     allDateWithMonth = json['all_date_with_month'] != null
//         ? new AllDateWithMonth.fromJson(json['all_date_with_month'])
//         : null;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     if (this.allDateWithMonth != null) {
//       data['all_date_with_month'] = this.allDateWithMonth!.toJson();
//     }
//     return data;
//   }
// }

// class AllDateWithMonth {
//   String? month;
//   List<DateList>? dateList;

//   AllDateWithMonth({this.month, this.dateList});

//   AllDateWithMonth.fromJson(Map<String, dynamic> json) {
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
//   String? fullName;

//   DateList({this.date, this.fullName});

//   DateList.fromJson(Map<String, dynamic> json) {
//     date = json['date'];
//     fullName = json['fullName'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['date'] = this.date;
//     data['fullName'] = this.fullName;
//     return data;
//   }
// }