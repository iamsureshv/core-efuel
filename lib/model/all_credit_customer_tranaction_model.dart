class AllCreditCustomerTransactionModel {
  String? status;
  String? message;
  List<PaymentReciveList>? paymentReciveList;

  AllCreditCustomerTransactionModel(
      {this.status, this.message, this.paymentReciveList});

  AllCreditCustomerTransactionModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['payment_recive_list'] != null) {
      paymentReciveList = <PaymentReciveList>[];
      json['payment_recive_list'].forEach((v) {
        paymentReciveList!.add(new PaymentReciveList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.paymentReciveList != null) {
      data['payment_recive_list'] =
          this.paymentReciveList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PaymentReciveList {
  int? paymentId;
  String? status;
  String? fullName;
  double? amount;
  String? date;
  String? paymentType;
  String? transactionNumber;
  String? remark;
  String? monthYear;

  PaymentReciveList(
      {this.paymentId,
      this.status,
      this.fullName,
      this.amount,
      this.date,
      this.paymentType,
      this.transactionNumber,
      this.remark,
      this.monthYear});

  PaymentReciveList.fromJson(Map<String, dynamic> json) {
    paymentId = json['paymentId'] ?? 0;
    status = json['status'] ?? "";
    fullName = json['fullName'] ?? "";
    amount = json['amount'] ?? 0.0;
    date = json['date'] ?? "";
    paymentType = json['paymentType'] ?? "";
    transactionNumber = json['transactionNumber'] ?? "-";
    remark = json['remark'] ?? "";
    monthYear = json['monthYear'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['paymentId'] = this.paymentId;
    data['status'] = this.status;
    data['fullName'] = this.fullName;
    data['amount'] = this.amount;
    data['date'] = this.date;
    data['paymentType'] = this.paymentType;
    data['transactionNumber'] = this.transactionNumber;
    data['remark'] = this.remark;
    data['monthYear'] = this.monthYear;
    return data;
  }
}
