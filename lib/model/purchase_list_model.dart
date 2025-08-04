class PurchaseListModel {
  String? month;
  List<PurchaseList>? purchaseList;

  PurchaseListModel({this.month, this.purchaseList});

  PurchaseListModel.fromJson(Map<String, dynamic> json) {
    month = json['month'];
    if (json['purchaseList'] != null) {
      purchaseList = <PurchaseList>[];
      json['purchaseList'].forEach((v) {
        purchaseList!.add(new PurchaseList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['month'] = this.month;
    if (this.purchaseList != null) {
      data['purchaseList'] = this.purchaseList!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  PurchaseListModel copyWith(
      {String? month, List<PurchaseList>? purchaseList}) {
    return PurchaseListModel(
      month: month ?? this.month,
      purchaseList: purchaseList ?? this.purchaseList,
    );
  }
}

class PurchaseList {
  String? vendorName;
  String? createdDate;
  String? invoiceDate;
  String? invoiceNo;
  int? purchaseId;
  String? purchaseReqType;

  PurchaseList(
      {this.vendorName,
      this.createdDate,
      this.invoiceDate,
      this.invoiceNo,
      this.purchaseId,
      this.purchaseReqType});

  PurchaseList.fromJson(Map<String, dynamic> json) {
    vendorName = json['vendorName'];
    createdDate = json['createdDate'];
    invoiceDate = json['invoiceDate'];
    invoiceNo = json['invoiceNo'];
    purchaseId = json['purchaseId'];
    purchaseReqType = json['purchaseReqType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['vendorName'] = this.vendorName;
    data['createdDate'] = this.createdDate;
    data['invoiceDate'] = this.invoiceDate;
    data['invoiceNo'] = this.invoiceNo;
    data['purchaseId'] = this.purchaseId;
    data['purchaseReqType'] = this.purchaseReqType;
    return data;
  }
}
