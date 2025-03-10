
class CreditApprovalListModel {
    int? id;
    String? customerName;
    String? companyName;
    String? createdDate;
    String? createdBy;
    String? creditReqType;

    CreditApprovalListModel({this.id, this.customerName, this.companyName, this.createdDate, this.createdBy, this.creditReqType});

    CreditApprovalListModel.fromJson(Map<String, dynamic> json) {
        id = json["id"]??0;
        customerName = json["customerName"]??"";
        companyName = json["companyName"]??"";
        createdDate = json["createdDate"]??"";
        createdBy = json["createdBy"]??"";
        creditReqType = json["creditReqType"]??"";
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["id"] = id;
        _data["customerName"] = customerName;
        _data["companyName"] = companyName;
        _data["createdDate"] = createdDate;
        _data["createdBy"] = createdBy;
        _data["creditReqType"] = creditReqType;
        return _data;
    }
}