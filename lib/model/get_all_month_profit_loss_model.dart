class GetProfitListModel {
  String? status;
  String? message;
  List<String>? availableMonths;

  GetProfitListModel({this.status, this.message, this.availableMonths});

  GetProfitListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    availableMonths =
        (json['availableMonths'] as List?)?.map((e) => e.toString()).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    data['availableMonths'] = this.availableMonths;
    return data;
  }
}
