class ViewOtherExpanseModel {
  int? id;
  String? title;
  double? amount;
  String? description;
  String? expenseDate;
  String? billImage;
  String? billImageFile;
  String? billImageBase64;
  String? createdBy;

  ViewOtherExpanseModel(
      {this.id,
      this.title,
      this.amount,
      this.description,
      this.expenseDate,
      this.billImage,
      this.billImageFile,
      this.billImageBase64,
      this.createdBy});

  ViewOtherExpanseModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    title = json['title'] ?? "";
    amount = json['amount'] ?? 0.0;
    description = json['description'] ?? "";
    expenseDate = json['expenseDate'] ?? "";
    billImage = json['billImage'] ?? "";
    billImageFile = json['billImageFile'] ?? "";
    billImageBase64 = json['billImageBase64'] ?? "";
    createdBy = json["createdBy"] ?? "";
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
    data['billImageBase64'] = this.billImageBase64;
    data['createdBy'] = this.createdBy;

    return data;
  }
}
