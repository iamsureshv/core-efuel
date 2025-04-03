class CreditApprovalListModel {
  int? id;
  String? customerName;
  String? companyName;
  String? createdDate;
  String? createdBy;
  int? creditId;
  String? createdByEmailId;
  String? creditReqType;
  String? status;

  CreditApprovalListModel(
      {this.id,
      this.customerName,
      this.companyName,
      this.createdDate,
      this.createdBy,
      this.creditId,
      this.createdByEmailId,
      this.creditReqType,
      this.status});

  CreditApprovalListModel.fromJson(Map<String, dynamic> json) {
    id = json["id"] ?? 0;
    customerName = json["customerName"] ?? "";
    companyName = json["companyName"] ?? "";
    createdDate = json["createdDate"] ?? "";
    createdBy = json["createdBy"] ?? "";
    creditId = json["creditId"] ?? 0;
    createdByEmailId = json["createdByEmailId"] ?? "";
    creditReqType = json["creditReqType"] ?? "";
    status = json["status"] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["id"] = id;
    _data["customerName"] = customerName;
    _data["companyName"] = companyName;
    _data["createdDate"] = createdDate;
    _data["createdBy"] = createdBy;
    _data["creditId"] = creditId;
    _data["createdByEmailId"] = createdByEmailId;
    _data["creditReqType"] = creditReqType;
    _data["status"] = status;

    return _data;
  }
}
