class ViewExpensesModel {
  String? dgFuelReceipt;
  String? dgFuelVideo;
  String? dgFuelReceiptFile;
  String? dgFuelVideoFile;
  double? volume;
  double? totalAmount;
  int? expenseId;

  ViewExpensesModel(
      {this.dgFuelReceipt,
      this.dgFuelVideo,
      this.volume,
      this.totalAmount,
      this.dgFuelReceiptFile,
      this.dgFuelVideoFile,
      this.expenseId});

  ViewExpensesModel.fromJson(Map<String, dynamic> json) {
    dgFuelReceipt = json['dgFuelReceipt'];
    dgFuelVideo = json['dgFuelVideo'];
    volume = json['volume'];
    dgFuelVideoFile = json['dgFuelVideoFile'];
    dgFuelReceiptFile = json['dgFuelReceiptFile'];
    totalAmount = json['totalAmount'];
    expenseId = json['expenseId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['dgFuelReceipt'] = this.dgFuelReceipt;
    data['dgFuelVideo'] = this.dgFuelVideo;
    data['volume'] = this.volume;
    data['dgFuelReceiptFile'] = this.dgFuelReceiptFile;
    data['dgFuelVideoFile'] = this.dgFuelVideoFile;

    data['totalAmount'] = this.totalAmount;
    data['expenseId'] = this.expenseId;
    return data;
  }
}
