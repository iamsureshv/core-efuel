class PayMentDetailSaleCalculation {
  String? paymentType;
  double? amount;
  String? paymentImage;
  String? paymentImageFile;

  PayMentDetailSaleCalculation(
      {this.paymentType,
      this.amount,
      this.paymentImage,
      this.paymentImageFile});

  PayMentDetailSaleCalculation.fromJson(Map<String, dynamic> json) {
    paymentType = json['paymentType'];
    amount = json['amount'];
    paymentImage = json['paymentImage'];
    paymentImageFile = json['paymentImageFile'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['paymentType'] = this.paymentType;
    data['amount'] = this.amount;
    data['paymentImage'] = this.paymentImage;
    data['paymentImageFile'] = this.paymentImageFile;
    return data;
  }
}


// class PayMentDetailSaleCalculation {
//     String? paymentType;
//     int? amount;
//     String? paymentImageFile;

//     PayMentDetailSaleCalculation({this.paymentType, this.amount, this.paymentImageFile});

//     PayMentDetailSaleCalculation.fromJson(Map<String, dynamic> json) {
//         paymentType = json["paymentType"];
//         amount = json["amount"];
//         paymentImageFile = json["paymentImageFile"];
//     }

//     Map<String, dynamic> toJson() {
//         final Map<String, dynamic> _data = <String, dynamic>{};
//         _data["paymentType"] = paymentType;
//         _data["amount"] = amount;
//         _data["paymentImageFile"] = paymentImageFile;
//         return _data;
//     }
// }