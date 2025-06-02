class DashboardCreditAndPaymentModel {
  double? totalCredit;
  double? totalPayment;
  List<MonthWiseRecordsResponses>? monthWiseRecordsResponses;
  List<CreditResponses>? creditResponses;
  List<PaymentDashboardResponses>? paymentDashboardResponses;

  DashboardCreditAndPaymentModel(
      {this.totalCredit,
      this.totalPayment,
      this.monthWiseRecordsResponses,
      this.creditResponses,
      this.paymentDashboardResponses});

  DashboardCreditAndPaymentModel.fromJson(Map<String, dynamic> json) {
    totalCredit = json['totalCredit'];
    totalPayment = json['totalPayment'];
    if (json['monthWiseRecordsResponses'] != null) {
      monthWiseRecordsResponses = <MonthWiseRecordsResponses>[];
      json['monthWiseRecordsResponses'].forEach((v) {
        monthWiseRecordsResponses!
            .add(new MonthWiseRecordsResponses.fromJson(v));
      });
    }
    if (json['creditResponses'] != null) {
      creditResponses = <CreditResponses>[];
      json['creditResponses'].forEach((v) {
        creditResponses!.add(new CreditResponses.fromJson(v));
      });
    }
    if (json['paymentDashboardResponses'] != null) {
      paymentDashboardResponses = <PaymentDashboardResponses>[];
      json['paymentDashboardResponses'].forEach((v) {
        paymentDashboardResponses!
            .add(new PaymentDashboardResponses.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['totalCredit'] = this.totalCredit;
    data['totalPayment'] = this.totalPayment;
    if (this.monthWiseRecordsResponses != null) {
      data['monthWiseRecordsResponses'] =
          this.monthWiseRecordsResponses!.map((v) => v.toJson()).toList();
    }
    if (this.creditResponses != null) {
      data['creditResponses'] =
          this.creditResponses!.map((v) => v.toJson()).toList();
    }
    if (this.paymentDashboardResponses != null) {
      data['paymentDashboardResponses'] =
          this.paymentDashboardResponses!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class MonthWiseRecordsResponses {
  String? month;
  String? creditCustomerName;
  double? creditAmount;
  double? paymentAmount;

  MonthWiseRecordsResponses(
      {this.month,
      this.creditCustomerName,
      this.creditAmount,
      this.paymentAmount});

  MonthWiseRecordsResponses.fromJson(Map<String, dynamic> json) {
    month = json['month'];
    creditCustomerName = json['creditCustomerName'];
    creditAmount = json['creditAmount'];
    paymentAmount = json['paymentAmount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['month'] = this.month;
    data['creditCustomerName'] = this.creditCustomerName;
    data['creditAmount'] = this.creditAmount;
    data['paymentAmount'] = this.paymentAmount;
    return data;
  }
}

class CreditResponses {
  String? creditCustomerName;
  double? creditAmount;
  String? creditDate;

  CreditResponses(
      {this.creditCustomerName, this.creditAmount, this.creditDate});

  CreditResponses.fromJson(Map<String, dynamic> json) {
    creditCustomerName = json['creditCustomerName'];
    creditAmount = json['creditAmount'];
    creditDate = json['creditDate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['creditCustomerName'] = this.creditCustomerName;
    data['creditAmount'] = this.creditAmount;
    data['creditDate'] = this.creditDate;
    return data;
  }
}

class PaymentDashboardResponses {
  String? creditCustomerName;
  double? paymentAmount;
  String? createdDate;

  PaymentDashboardResponses(
      {this.creditCustomerName, this.paymentAmount, this.createdDate});

  PaymentDashboardResponses.fromJson(Map<String, dynamic> json) {
    creditCustomerName = json['creditCustomerName'];
    paymentAmount = json['paymentAmount'];
    createdDate = json['createdDate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['creditCustomerName'] = this.creditCustomerName;
    data['paymentAmount'] = this.paymentAmount;
    data['createdDate'] = this.createdDate;
    return data;
  }
}
