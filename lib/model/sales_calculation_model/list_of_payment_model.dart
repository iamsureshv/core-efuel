class ListOfPaymentModel {
  String? paymentType;
  double? amount;
  String? paymentImage;
  String? paymentImageFile;

  ListOfPaymentModel(
      {this.paymentType,
      this.amount,
      this.paymentImage,
      this.paymentImageFile});

  ListOfPaymentModel.fromJson(Map<String, dynamic> json) {
    paymentType = json['paymentType'] ?? "";
    amount = json['amount'] ?? 0.0;
    paymentImage = json['paymentImage'] ?? "";
    paymentImageFile = json['paymentImageFile'] ?? "";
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
