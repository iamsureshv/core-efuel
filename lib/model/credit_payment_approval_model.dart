class CreditPaymentModel {
  String? message;
  String? status;
  List<PendingCreditPaymentList>? pendingCreditPaymentList;

  CreditPaymentModel(
      {this.message, this.status, this.pendingCreditPaymentList});

  CreditPaymentModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    status = json['status'];
    if (json['pending_credit_payment_list'] != null) {
      pendingCreditPaymentList = <PendingCreditPaymentList>[];
      json['pending_credit_payment_list'].forEach((v) {
        pendingCreditPaymentList!.add(new PendingCreditPaymentList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    data['status'] = this.status;
    if (this.pendingCreditPaymentList != null) {
      data['pending_credit_payment_list'] =
          this.pendingCreditPaymentList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PendingCreditPaymentList {
  int? id;
  String? customerName;
  String? managerName;
  double? amount;
  String? date;
  String? paymentType;
  String? transactionNumber;
  String? remark;

  PendingCreditPaymentList(
      {this.id,
      this.customerName,
      this.managerName,
      this.amount,
      this.date,
      this.paymentType,
      this.transactionNumber,
      this.remark});

  PendingCreditPaymentList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    customerName = json['customerName'];
    managerName = json['managerName'];
    amount = json['amount'];
    date = json['date'];
    paymentType = json['paymentType'];
    transactionNumber = json['transactionNumber'];
    remark = json['remark'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['customerName'] = this.customerName;
    data['managerName'] = this.managerName;
    data['amount'] = this.amount;
    data['date'] = this.date;
    data['paymentType'] = this.paymentType;
    data['transactionNumber'] = this.transactionNumber;
    data['remark'] = this.remark;
    return data;
  }
}
