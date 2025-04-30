class ViewOtherExpanseModel {
  int? id;
  String? title;
  double? amount;
  String? description;
  String? expenseDate;
  String? billImage;

  ViewOtherExpanseModel(
      {this.id,
      this.title,
      this.amount,
      this.description,
      this.expenseDate,
      this.billImage});

  ViewOtherExpanseModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    amount = json['amount'];
    description = json['description'];
    expenseDate = json['expenseDate'];
    billImage = json['billImage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['amount'] = this.amount;
    data['description'] = this.description;
    data['expenseDate'] = this.expenseDate;
    data['billImage'] = this.billImage;
    return data;
  }
}