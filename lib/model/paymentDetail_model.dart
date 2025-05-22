
class PayMentDetailSaleCalculation {
    String? paymentType;
    int? amount;
    String? paymentImageFile;

    PayMentDetailSaleCalculation({this.paymentType, this.amount, this.paymentImageFile});

    PayMentDetailSaleCalculation.fromJson(Map<String, dynamic> json) {
        paymentType = json["paymentType"];
        amount = json["amount"];
        paymentImageFile = json["paymentImageFile"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["paymentType"] = paymentType;
        _data["amount"] = amount;
        _data["paymentImageFile"] = paymentImageFile;
        return _data;
    }
}