class PaymentReceivedModel {
  String? status;
  List<PaymentReciveList>? paymentReciveList;
  String? message;

  PaymentReceivedModel({this.status, this.paymentReciveList, this.message});

  PaymentReceivedModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['payment_recive_list'] != null) {
      paymentReciveList = <PaymentReciveList>[];
      json['payment_recive_list'].forEach((v) {
        paymentReciveList!.add(new PaymentReciveList.fromJson(v));
      });
    }
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.paymentReciveList != null) {
      data['payment_recive_list'] =
          this.paymentReciveList!.map((v) => v.toJson()).toList();
    }
    data['message'] = this.message;
    return data;
  }
}

class PaymentReciveList {
  String? fullName;
  double? amount;
  String? date;
  String? paymentType;
  String? transactionNumber;
  String? remark;
  String? monthYear;

  PaymentReciveList(
      {this.fullName,
      this.amount,
      this.date,
      this.paymentType,
      this.transactionNumber,
      this.remark,
      this.monthYear});

  PaymentReciveList.fromJson(Map<String, dynamic> json) {
    fullName = json['fullName'];
    amount = json['amount'];
    date = json['date'];
    paymentType = json['paymentType'];
    transactionNumber = json['transactionNumber'];
    remark = json['remark'];
    monthYear = json['monthYear'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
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
