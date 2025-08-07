class GetCreditListModel {
  int? customerId;
  String? customerName;
  String? createdBy;
  String? createdByUserId;
  String? companyName;
  String? createdDate;
  String? creditReqType;
  int? creditId;
  List<int>? creditIds;
  String? status;

  GetCreditListModel({
    this.customerId,
    this.customerName,
    this.createdBy,
    this.createdByUserId,
    this.companyName,
    this.createdDate,
    this.creditReqType,
    this.creditId,
    this.creditIds,
    this.status,
  });

  GetCreditListModel.fromJson(Map<String, dynamic> json) {
    customerId = json['customerId'] ?? 0;
    customerName = json['customerName'] ?? "";
    createdBy = json['createdBy'] ?? "";
    createdByUserId = json['createdByUserId'] ?? "";
    companyName = json['companyName'] ?? "";
    createdDate = json['createdDate'] ?? "";
    creditReqType = json['creditReqType'] ?? "";
    creditId = json['creditId'] ?? 0;
    status = json['status'] ?? "";

    // Handling creditIds list from JSON
    if (json['creditIds'] != null) {
      creditIds = List<int>.from(json['creditIds']);
    } else {
      creditIds = [];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['customerId'] = customerId;
    data['customerName'] = customerName;
    data['createdBy'] = createdBy;
    data['companyName'] = companyName;
    data['createdByUserId'] = createdByUserId;
    data['createdDate'] = createdDate;
    data['creditReqType'] = creditReqType;
    data['creditId'] = creditId;
    data['status'] = status;

    // Handling creditIds list in JSON serialization
    data['creditIds'] = creditIds ?? [];

    return data;
  }
}


// class GetCreditListModel {
//   int? customerId;
//   String? customerName;
//   String? createdBy;
//   String? createdByUserId;
//   String? companyName;
//   String? createdDate;
//   String? creditReqType;
//   int? creditId;
//   List<int> creditIds;
//   String? status;

//   GetCreditListModel(
//       {this.customerId,
//       this.customerName,
//       this.createdBy,
//       this.createdByUserId,
//       this.companyName,
//       this.createdDate,
//       this.creditReqType,
//       this.creditId,
//       this.status});

//   GetCreditListModel.fromJson(Map<String, dynamic> json) {
//     customerId = json['customerId'] ?? 0;
//     customerName = json['customerName'] ?? "";
//     createdBy = json['createdBy'] ?? "";
//     createdByUserId = json['createdByUserId'] ?? "";
//     companyName = json['companyName'] ?? "";
//     createdDate = json['createdDate'] ?? "";
//     creditReqType = json['creditReqType'] ?? "";
//     creditId = json['creditId'] ?? 0;
//     status = json['status'] ?? "";
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['customerId'] = this.customerId;
//     data['customerName'] = this.customerName;
//     data['createdBy'] = this.createdBy;
//     data['companyName'] = this.companyName;
//     data['createdByUserId'] = this.createdByUserId;
//     data['createdDate'] = this.createdDate;
//     data['creditReqType'] = this.creditReqType;
//     data['creditId'] = this.creditId;
//     data['status'] = this.status;
//     return data;
//   }
// }
