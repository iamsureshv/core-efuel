class SalesCalculationApprovalModel {
  int? salesCalculationId;
  String? createdDate;
  String? createdBy;

  SalesCalculationApprovalModel(
      {this.salesCalculationId, this.createdDate, this.createdBy});

  SalesCalculationApprovalModel.fromJson(Map<String, dynamic> json) {
    salesCalculationId = json['salesCalculationId'];
    createdDate = json['createdDate'];
    createdBy = json['createdBy'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['salesCalculationId'] = this.salesCalculationId;
    data['createdDate'] = this.createdDate;
    data['createdBy'] = this.createdBy;
    return data;
  }
}