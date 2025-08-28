class AllComplainesList {
  String? status;
  String? message;
  DateList? dateList;

  AllComplainesList({this.status, this.message, this.dateList});

  AllComplainesList.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    dateList = json['date_list'] != null
        ? new DateList.fromJson(json['date_list'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.dateList != null) {
      data['date_list'] = this.dateList!.toJson();
    }
    return data;
  }
}

class DateList {
  List<Months>? months;

  DateList({this.months});

  DateList.fromJson(Map<String, dynamic> json) {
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
  List<DateMonthList>? dateList;

  Months({this.month, this.dateList});

  Months.fromJson(Map<String, dynamic> json) {
    month = json['month'];
    if (json['date_list'] != null) {
      dateList = <DateMonthList>[];
      json['date_list'].forEach((v) {
        dateList!.add(new DateMonthList.fromJson(v));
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

class DateMonthList {
  String? date;

  DateMonthList({this.date});

  DateMonthList.fromJson(Map<String, dynamic> json) {
    date = json['date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['date'] = this.date;
    return data;
  }
}


// class AllComplainesList {
//   String? status;
//   String? message;
//   DateList? dateList;

//   AllComplainesList({this.status, this.message, this.dateList});

//   AllComplainesList.fromJson(Map<String, dynamic> json) {
//     status = json['status'];
//     message = json['message'];
//     dateList = json['date_list'] != null
//         ? new DateList.fromJson(json['date_list'])
//         : null;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['status'] = this.status;
//     data['message'] = this.message;
//     if (this.dateList != null) {
//       data['date_list'] = this.dateList!.toJson();
//     }
//     return data;
//   }
// }

// class DateList {
//   String? months;
//   List<DateMonthList>? dateList;

//   DateList({this.months, this.dateList});

//   DateList.fromJson(Map<String, dynamic> json) {
//     months = json['months'];
//     if (json['date_list'] != null) {
//       dateList = <DateMonthList>[];
//       json['date_list'].forEach((v) {
//         dateList!.add(new DateMonthList.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['months'] = this.months;
//     if (this.dateList != null) {
//       data['date_list'] = this.dateList!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class DateMonthList {
//   String? date;

//   DateMonthList({this.date});

//   DateMonthList.fromJson(Map<String, dynamic> json) {
//     date = json['date'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['date'] = this.date;
//     return data;
//   }
// }
