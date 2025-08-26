class NonFuleSaleListModel {
  List<Months>? months;

  NonFuleSaleListModel({this.months});

  NonFuleSaleListModel.fromJson(Map<String, dynamic> json) {
    if (json['months'] != null) {
      months = <Months>[];
      json['months'].forEach((v) {
        months!.add(new Months.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.months != null) {
      data['months'] = this.months!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Months {
  String? month;
  List<DateList>? dateList;

  Months({this.month, this.dateList});

  Months.fromJson(Map<String, dynamic> json) {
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


// class NonFuleSaleListModel {
//   String? month;
//   List<DateList>? dateList;

//   NonFuleSaleListModel({this.month, this.dateList});

//   NonFuleSaleListModel.fromJson(Map<String, dynamic> json) {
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