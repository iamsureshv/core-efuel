class GetCreditListModel {
  int? customerId;
  String? customerName;
  String? createdBy;
  String? companyName;
  String? assignedToUserName;
  String? approvedDate;
  String? createdDate;
  String? creditReqType;
  String? status;
  List<int>? creditIds;

  GetCreditListModel(
      {this.customerId,
      this.customerName,
      this.createdBy,
      this.companyName,
      this.assignedToUserName,
      this.approvedDate,
      this.createdDate,
      this.creditReqType,
      this.status,
      this.creditIds});

  GetCreditListModel.fromJson(Map<String, dynamic> json) {
    customerId = json["customerId"] ?? 0;
    customerName = json["customerName"] ?? "";
    createdBy = json["createdBy"] ?? "";
    assignedToUserName = json["assignedToUserName"] ?? "";
    companyName = json["companyName"] ?? "";
    approvedDate = json["approvedDate"] ?? "";
    createdDate = json["createdDate"] ?? "";
    creditReqType = json["creditReqType"] ?? "";
    status = json["status"];
    creditIds =
        json["creditIds"] == null ? null : List<int>.from(json["creditIds"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["customerId"] = customerId;
    _data["customerName"] = customerName;
    _data["createdBy"] = createdBy;
    _data["companyName"] = companyName;
    _data["approvedDate"] = approvedDate;
    _data["assignedToUserName"] = assignedToUserName;
    _data["createdDate"] = createdDate;
    _data["creditReqType"] = creditReqType;
    _data["status"] = status;
    if (creditIds != null) {
      _data["creditIds"] = creditIds;
    }
    return _data;
  }
}
