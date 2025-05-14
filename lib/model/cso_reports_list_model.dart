class CSOReportsListModel {
  String? month;
  List<String>? serialNos;

  CSOReportsListModel({this.month, this.serialNos});

  CSOReportsListModel.fromJson(Map<String, dynamic> json) {
    month = json['month'];
    if (json['serialNos'] != null) {
      serialNos = List<String>.from(json['serialNos']);
    } else {
      serialNos = null;
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['month'] = this.month;
    data['serialNos'] = this.serialNos;
    return data;
  }
}
