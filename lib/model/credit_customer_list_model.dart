class CreditCustomerListModel {
  int? id;
  String? name;
  String? companyName;
  String? phoneNumber;

  CreditCustomerListModel(
      {this.id, this.name, this.companyName, this.phoneNumber});

  CreditCustomerListModel.fromJson(Map<String, dynamic> json) {
    id = json['id']??0;
    name = json['name']??"";
    companyName = json['companyName']??"";
    phoneNumber = json['phoneNumber']??"";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['companyName'] = this.companyName;
    data['phoneNumber'] = this.phoneNumber;
    return data;
  }
}
