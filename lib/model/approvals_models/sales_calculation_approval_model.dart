class SalesCalculationApprovalModel {
  int? salesCalculationId;
  double? openingBalance;
  String? status;
  String? createdDate;
  String? createdBy;

  SalesCalculationApprovalModel(
      {this.salesCalculationId,
      this.openingBalance,
      this.status,
      this.createdDate,
      this.createdBy});

  SalesCalculationApprovalModel.fromJson(Map<String, dynamic> json) {
    salesCalculationId = json['salesCalculationId'];
    openingBalance = json['openingBalance'];
    status = json['status'];
    createdDate = json['createdDate'];
    createdBy = json['createdBy'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['salesCalculationId'] = this.salesCalculationId;
    data['openingBalance'] = this.openingBalance;
    data['status'] = this.status;
    data['createdDate'] = this.createdDate;
    data['createdBy'] = this.createdBy;
    return data;
  }
}
