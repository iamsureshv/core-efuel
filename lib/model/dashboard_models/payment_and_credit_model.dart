class DashboardCreditAndPaymentModel {
  List<CreditResponses>? creditResponses;
  Null? paymentDashboardResponses;

  DashboardCreditAndPaymentModel(
      {this.creditResponses, this.paymentDashboardResponses});

  DashboardCreditAndPaymentModel.fromJson(Map<String, dynamic> json) {
    if (json['creditResponses'] != null) {
      creditResponses = <CreditResponses>[];
      json['creditResponses'].forEach((v) {
        creditResponses!.add(new CreditResponses.fromJson(v));
      });
    }
    paymentDashboardResponses = json['paymentDashboardResponses'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.creditResponses != null) {
      data['creditResponses'] =
          this.creditResponses!.map((v) => v.toJson()).toList();
    }
    data['paymentDashboardResponses'] = this.paymentDashboardResponses;
    return data;
  }
}

class CreditResponses {
  String? creditCustomerName;
  int? creditAmount;

  CreditResponses({this.creditCustomerName, this.creditAmount});

  CreditResponses.fromJson(Map<String, dynamic> json) {
    creditCustomerName = json['creditCustomerName'];
    creditAmount = json['creditAmount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['creditCustomerName'] = this.creditCustomerName;
    data['creditAmount'] = this.creditAmount;
    return data;
  }
}