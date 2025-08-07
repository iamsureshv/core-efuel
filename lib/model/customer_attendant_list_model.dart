class CustomerAttendantListModel {
  int? id;
  String? customerAttendantName;

  CustomerAttendantListModel({this.id, this.customerAttendantName});

  CustomerAttendantListModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    customerAttendantName = json['customerAttendantName'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['customerAttendantName'] = this.customerAttendantName;
    return data;
  }
}
