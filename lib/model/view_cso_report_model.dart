class ViewCsoListModel {
  String? fromDate;
  String? toDate;
  String? serialNumber;
  List<CsoDetailResponse>? csoDetailResponse;

  ViewCsoListModel(
      {this.fromDate, this.toDate, this.serialNumber, this.csoDetailResponse});

  ViewCsoListModel.fromJson(Map<String, dynamic> json) {
    fromDate = json['fromDate'];
    toDate = json['toDate'];
    serialNumber = json['serialNumber'];
    if (json['csoDetailResponse'] != null) {
      csoDetailResponse = <CsoDetailResponse>[];
      json['csoDetailResponse'].forEach((v) {
        csoDetailResponse!.add(new CsoDetailResponse.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fromDate'] = this.fromDate;
    data['toDate'] = this.toDate;
    data['serialNumber'] = this.serialNumber;
    if (this.csoDetailResponse != null) {
      data['csoDetailResponse'] =
          this.csoDetailResponse!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CsoDetailResponse {
  String? fuelType;
  double? openingStock;
  double? receipt;
  double? sale;
  double? balance;
  double? shortage;
  double? total;

  CsoDetailResponse(
      {this.fuelType,
      this.openingStock,
      this.receipt,
      this.sale,
      this.balance,
      this.shortage,
      this.total});

  CsoDetailResponse.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    openingStock = json['openingStock'];
    receipt = json['receipt'];
    sale = json['sale'];
    balance = json['balance'];
    shortage = json['shortage'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    data['openingStock'] = this.openingStock;
    data['receipt'] = this.receipt;
    data['sale'] = this.sale;
    data['balance'] = this.balance;
    data['shortage'] = this.shortage;
    data['total'] = this.total;
    return data;
  }
}
