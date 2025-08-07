class SalesAndPurchaseNonFuelModel {
  double? totalSalesKl;
  double? totalPurchaseKl;
  List<MonthlyData>? monthlyData;
  List<DailyTransactions>? dailyTransactions;

  SalesAndPurchaseNonFuelModel(
      {this.totalSalesKl,
      this.totalPurchaseKl,
      this.monthlyData,
      this.dailyTransactions});

  SalesAndPurchaseNonFuelModel.fromJson(Map<String, dynamic> json) {
    totalSalesKl = json['totalSalesKl'] ?? 0.0;
    totalPurchaseKl = json['totalPurchaseKl'] ?? 0.0;
    if (json['monthlyData'] != null) {
      monthlyData = <MonthlyData>[];
      json['monthlyData'].forEach((v) {
        monthlyData!.add(new MonthlyData.fromJson(v));
      });
    }
    if (json['dailyTransactions'] != null) {
      dailyTransactions = <DailyTransactions>[];
      json['dailyTransactions'].forEach((v) {
        dailyTransactions!.add(new DailyTransactions.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['totalSalesKl'] = this.totalSalesKl;
    data['totalPurchaseKl'] = this.totalPurchaseKl;
    if (this.monthlyData != null) {
      data['monthlyData'] = this.monthlyData!.map((v) => v.toJson()).toList();
    }
    if (this.dailyTransactions != null) {
      data['dailyTransactions'] =
          this.dailyTransactions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class MonthlyData {
  String? month;
  String? productType;
  double? salesKl;
  double? purchaseKl;

  MonthlyData({this.month, this.productType, this.salesKl, this.purchaseKl});

  MonthlyData.fromJson(Map<String, dynamic> json) {
    month = json['month'] ?? "";
    productType = json['productType'] ?? "";
    salesKl = json['salesKl'] ?? 0.0;
    purchaseKl = json['purchaseKl'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['month'] = this.month;
    data['productType'] = this.productType;
    data['salesKl'] = this.salesKl;
    data['purchaseKl'] = this.purchaseKl;
    return data;
  }
}

class DailyTransactions {
  String? date;
  String? productType;
  String? type;
  double? quantityKl;

  DailyTransactions({this.date, this.productType, this.type, this.quantityKl});

  DailyTransactions.fromJson(Map<String, dynamic> json) {
    date = json['date'] ?? "";
    productType = json['productType'] ?? "";
    type = json['type'] ?? "";
    quantityKl = json['quantityKl'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['date'] = this.date;
    data['productType'] = this.productType;
    data['type'] = this.type;
    data['quantityKl'] = this.quantityKl;
    return data;
  }
}
