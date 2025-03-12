
class ApprovedRequestListModel {
    String? month;
    List<ApprovedRequests>? approvedRequests;

    ApprovedRequestListModel({this.month, this.approvedRequests});

    ApprovedRequestListModel.fromJson(Map<String, dynamic> json) {
        month = json["month"]??"";
        approvedRequests = json["approvedRequests"] == null ? null : (json["approvedRequests"] as List).map((e) => ApprovedRequests.fromJson(e)).toList();
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["month"] = month;
        if(approvedRequests != null) {
            _data["approvedRequests"] = approvedRequests?.map((e) => e.toJson()).toList();
        }
        return _data;
    }
}

class ApprovedRequests {
    String? customerName;
    String? approvedBy;
    String? approvedDate;
    String? creditRequestType;

    ApprovedRequests({this.customerName, this.approvedBy, this.approvedDate, this.creditRequestType});

    ApprovedRequests.fromJson(Map<String, dynamic> json) {
        customerName = json["customerName"]??"";
        approvedBy = json["approvedBy"]??"";
        approvedDate = json["approvedDate"]??"";
        creditRequestType = json["creditRequestType"]??"";
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["customerName"] = customerName;
        _data["approvedBy"] = approvedBy;
        _data["approvedDate"] = approvedDate;
        _data["creditRequestType"] = creditRequestType;
        return _data;
    }
}