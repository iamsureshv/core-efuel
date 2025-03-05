class CreditCustomerListModel {
  String? name;
  String? company;

  CreditCustomerListModel({this.name, this.company});

  CreditCustomerListModel.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    company = json['company'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['company'] = this.company;

    return data;
  }
}
