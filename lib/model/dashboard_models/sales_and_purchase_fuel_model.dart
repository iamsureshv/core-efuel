class SalesAndPurchaseFuelModel {
  double? totalSalesKl;
  double? totalPurchaseKl;
  List<MonthlyData>? monthlyData;
  List<DailyTransactions>? dailyTransactions;

  SalesAndPurchaseFuelModel(
      {this.totalSalesKl,
      this.totalPurchaseKl,
      this.monthlyData,
      this.dailyTransactions});

  SalesAndPurchaseFuelModel.fromJson(Map<String, dynamic> json) {
    totalSalesKl = json['totalSalesKl'];
    totalPurchaseKl = json['totalPurchaseKl'];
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
  String? fuelType;
  double? salesKl;
  double? purchaseKl;

  MonthlyData({this.month, this.fuelType, this.salesKl, this.purchaseKl});

  MonthlyData.fromJson(Map<String, dynamic> json) {
    month = json['month'];
    fuelType = json['fuelType'];
    salesKl = json['salesKl'];
    purchaseKl = json['purchaseKl'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['month'] = this.month;
    data['fuelType'] = this.fuelType;
    data['salesKl'] = this.salesKl;
    data['purchaseKl'] = this.purchaseKl;
    return data;
  }
}

class DailyTransactions {
  String? date;
  String? fuelType;
  String? type;
  double? quantityKl;

  DailyTransactions({this.date, this.fuelType, this.type, this.quantityKl});

  DailyTransactions.fromJson(Map<String, dynamic> json) {
    date = json['date'];
    fuelType = json['fuelType'];
    type = json['type'];
    quantityKl = json['quantityKl'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['date'] = this.date;
    data['fuelType'] = this.fuelType;
    data['type'] = this.type;
    data['quantityKl'] = this.quantityKl;
    return data;
  }
}



// class SalesAndPurchaseModel {
//   String? stockType;
//   double? totalSalesKl;
//   double? totalPurchaseKl;
//   List<MonthlyData>? monthlyData;
//   List<DailyTransactions>? dailyTransactions;

//   SalesAndPurchaseModel(
//       {this.stockType,
//       this.totalSalesKl,
//       this.totalPurchaseKl,
//       this.monthlyData,
//       this.dailyTransactions});

//   SalesAndPurchaseModel.fromJson(Map<String, dynamic> json) {
//     stockType = json['stock_type'];
//     totalSalesKl = json['total_sales_kl'];
//     totalPurchaseKl = json['total_purchase_kl'];
//     if (json['monthly_data'] != null) {
//       monthlyData = <MonthlyData>[];
//       json['monthly_data'].forEach((v) {
//         monthlyData!.add(new MonthlyData.fromJson(v));
//       });
//     }
//     if (json['daily_transactions'] != null) {
//       dailyTransactions = <DailyTransactions>[];
//       json['daily_transactions'].forEach((v) {
//         dailyTransactions!.add(new DailyTransactions.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['stock_type'] = this.stockType;
//     data['total_sales_kl'] = this.totalSalesKl;
//     data['total_purchase_kl'] = this.totalPurchaseKl;
//     if (this.monthlyData != null) {
//       data['monthly_data'] = this.monthlyData!.map((v) => v.toJson()).toList();
//     }
//     if (this.dailyTransactions != null) {
//       data['daily_transactions'] =
//           this.dailyTransactions!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class MonthlyData {
//   String? month;
//   double? salesKl;
//   double? purchaseKl;

//   MonthlyData({this.month, this.salesKl, this.purchaseKl});

//   MonthlyData.fromJson(Map<String, dynamic> json) {
//     month = json['month'];
//     salesKl = json['sales_kl'];
//     purchaseKl = json['purchase_kl'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['month'] = this.month;
//     data['sales_kl'] = this.salesKl;
//     data['purchase_kl'] = this.purchaseKl;
//     return data;
//   }
// }

// class DailyTransactions {
//   String? date;
//   String? type;
//   double? quantityKl;

//   DailyTransactions({this.date, this.type, this.quantityKl});

//   DailyTransactions.fromJson(Map<String, dynamic> json) {
//     date = json['date'];
//     type = json['type'];
//     quantityKl = json['quantity_kl'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['date'] = this.date;
//     data['type'] = this.type;
//     data['quantity_kl'] = this.quantityKl;
//     return data;
//   }
// }