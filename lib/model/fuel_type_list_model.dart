class FuelTypeListModel {
  String? message;
  String? status;
  List<String>? fuelList;

  FuelTypeListModel({this.message, this.status, this.fuelList});

  FuelTypeListModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    status = json['status'];
    fuelList = json['fuel_list'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    data['status'] = this.status;
    data['fuel_list'] = this.fuelList;
    return data;
  }
}