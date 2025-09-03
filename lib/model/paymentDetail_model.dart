class PayMentDetailSaleCalculation {
  String? paymentType;
  double? amount;
  double? carryForward;
  String? utrNo;
  String? paymentImage;
  String? paymentImageFile;

  PayMentDetailSaleCalculation(
      {this.paymentType,
      this.amount,
      this.carryForward,
      this.utrNo,
      this.paymentImage,
      this.paymentImageFile});

  PayMentDetailSaleCalculation.fromJson(Map<String, dynamic> json) {
    paymentType = json['paymentType']??"";
    amount = json['amount']??0;
    carryForward = json['carryForward']??0;
    utrNo = json['utrNo']??"";
    paymentImage = json['paymentImage']??"";
    paymentImageFile = json['paymentImageFile']??"";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['paymentType'] = this.paymentType;
    data['amount'] = this.amount;
    data['carryForward'] = this.carryForward;
    data['utrNo'] = this.utrNo;
    data['paymentImage'] = this.paymentImage;
    data['paymentImageFile'] = this.paymentImageFile;
    return data;
  }
}
