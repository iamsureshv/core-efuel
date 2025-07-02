class CSOReportsListModel {
  String? month;
  SerialNos? serialNos;

  CSOReportsListModel({this.month, this.serialNos});

  CSOReportsListModel.fromJson(Map<String, dynamic> json) {
    month = json['month'];
    serialNos = json['serialNos'] != null
        ? new SerialNos.fromJson(json['serialNos'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['month'] = this.month;
    if (this.serialNos != null) {
      data['serialNos'] = this.serialNos!.toJson();
    }
    return data;
  }
}

class SerialNos {
  String? secondHalf;
  String? firstHalf;

  SerialNos({this.secondHalf, this.firstHalf});

  SerialNos.fromJson(Map<String, dynamic> json) {
    secondHalf = json['secondHalf'];
    firstHalf = json['firstHalf'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['secondHalf'] = this.secondHalf;
    data['firstHalf'] = this.firstHalf;
    return data;
  }
}


// class CSOReportsListModel {
//   String? month;
//   List<String>? serialNos;

//   CSOReportsListModel({this.month, this.serialNos});

//   CSOReportsListModel.fromJson(Map<String, dynamic> json) {
//     month = json['month'];
//     if (json['serialNos'] != null) {
//       serialNos = List<String>.from(json['serialNos']);
//     } else {
//       serialNos = null;
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['month'] = this.month;
//     data['serialNos'] = this.serialNos;
//     return data;
//   }
// }
