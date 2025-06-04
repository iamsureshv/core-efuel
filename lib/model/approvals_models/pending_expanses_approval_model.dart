class PendingApprovalExpansesModel {
  List<ExpenseData>? expenseData;
  String? status;
  String? message;

  PendingApprovalExpansesModel({this.expenseData, this.status, this.message});

  PendingApprovalExpansesModel.fromJson(Map<String, dynamic> json) {
    if (json['expense_data'] != null) {
      expenseData = <ExpenseData>[];
      json['expense_data'].forEach((v) {
        expenseData!.add(new ExpenseData.fromJson(v));
      });
    }
    status = json['status'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.expenseData != null) {
      data['expense_data'] = this.expenseData!.map((v) => v.toJson()).toList();
    }
    data['status'] = this.status;
    data['message'] = this.message;
    return data;
  }
}

class ExpenseData {
  int? id;
  String? title;
  double? amount;
  String? description;
  String? expenseDate;
  String? billImage;
  String? billImageBase64;
  String? dgFuelReceipt;
  String? dgFuelReceiptBase64;
  String? managerName;

  ExpenseData(
      {this.id,
      this.title,
      this.amount,
      this.description,
      this.expenseDate,
      this.billImage,
      this.billImageBase64,
      this.dgFuelReceipt,
      this.dgFuelReceiptBase64,
      this.managerName});

  ExpenseData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    amount = json['amount'];
    description = json['description'];
    expenseDate = json['expenseDate'];
    billImage = json['billImage'];
    billImageBase64 = json['billImageBase64'];
    dgFuelReceipt = json['dgFuelReceipt'];
    dgFuelReceiptBase64 = json['dgFuelReceiptBase64'];
    managerName = json['managerName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['amount'] = this.amount;
    data['description'] = this.description;
    data['expenseDate'] = this.expenseDate;
    data['billImage'] = this.billImage;
    data['billImageBase64'] = this.billImageBase64;
    data['dgFuelReceipt'] = this.dgFuelReceipt;
    data['dgFuelReceiptBase64'] = this.dgFuelReceiptBase64;
    data['managerName'] = this.managerName;
    return data;
  }
}