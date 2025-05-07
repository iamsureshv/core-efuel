class ViewOtherExpanseModel {
  int? id;
  String? title;
  double? amount;
  String? description;
  String? expenseDate;
  String? billImage;
  String? billImageFile;

  ViewOtherExpanseModel(
      {this.id,
      this.title,
      this.amount,
      this.description,
      this.expenseDate,
      this.billImage,
      this.billImageFile});

  ViewOtherExpanseModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    amount = json['amount'];
    description = json['description'];
    expenseDate = json['expenseDate'];
    billImage = json['billImage'];
    billImageFile = json['billImageFile'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['amount'] = this.amount;
    data['description'] = this.description;
    data['expenseDate'] = this.expenseDate;
    data['billImage'] = this.billImage;
    data['billImageFile'] = this.billImageFile;

    return data;
  }
}
