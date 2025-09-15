class SalesAndPurchaseNonFuelModel {
  NonFuelDashboard? nonFuelDashboard;
  String? message;

  SalesAndPurchaseNonFuelModel({this.nonFuelDashboard, this.message});

  SalesAndPurchaseNonFuelModel.fromJson(Map<String, dynamic> json) {
    nonFuelDashboard = json['nonFuelDashboard'] != null
        ? new NonFuelDashboard.fromJson(json['nonFuelDashboard'])
        : null;
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.nonFuelDashboard != null) {
      data['nonFuelDashboard'] = this.nonFuelDashboard!.toJson();
    }
    data['message'] = this.message;
    return data;
  }
}

class NonFuelDashboard {
  double? totalSalesQuantity;
  double? totalPurchaseQuantity;
  List<MonthlyData>? monthlyData;
  List<DailyTransactions>? dailyTransactions;

  NonFuelDashboard(
      {this.totalSalesQuantity,
      this.totalPurchaseQuantity,
      this.monthlyData,
      this.dailyTransactions});

  NonFuelDashboard.fromJson(Map<String, dynamic> json) {
    totalSalesQuantity = json['totalSalesQuantity'];
    totalPurchaseQuantity = json['totalPurchaseQuantity'];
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
    data['totalSalesQuantity'] = this.totalSalesQuantity;
    data['totalPurchaseQuantity'] = this.totalPurchaseQuantity;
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
  String? productCategory;
  double? salesQuantity;
  double? purchaseQuantity;

  MonthlyData(
      {this.month,
      this.productType,
      this.productCategory,
      this.salesQuantity,
      this.purchaseQuantity});

  MonthlyData.fromJson(Map<String, dynamic> json) {
    month = json['month'];
    productType = json['productType'];
    productCategory = json['productCategory'];
    salesQuantity = json['salesQuantity'];
    purchaseQuantity = json['purchaseQuantity'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['month'] = this.month;
    data['productType'] = this.productType;
    data['productCategory'] = this.productCategory;
    data['salesQuantity'] = this.salesQuantity;
    data['purchaseQuantity'] = this.purchaseQuantity;
    return data;
  }
}

class DailyTransactions {
  String? date;
  String? productType;
  String? type;
  double? quantity;

  DailyTransactions({this.date, this.productType, this.type, this.quantity});

  DailyTransactions.fromJson(Map<String, dynamic> json) {
    date = json['date'];
    productType = json['productType'];
    type = json['type'];
    quantity = json['quantity'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['date'] = this.date;
    data['productType'] = this.productType;
    data['type'] = this.type;
    data['quantity'] = this.quantity;
    return data;
  }
}

// class SalesAndPurchaseNonFuelModel {
//   double? totalSalesQuantity;
//   double? totalPurchaseQuantity;
//   List<MonthlyData>? monthlyData;
//   List<DailyTransactions>? dailyTransactions;

//   SalesAndPurchaseNonFuelModel(
//       {this.totalSalesQuantity,
//       this.totalPurchaseQuantity,
//       this.monthlyData,
//       this.dailyTransactions});

//   SalesAndPurchaseNonFuelModel.fromJson(Map<String, dynamic> json) {
//     totalSalesQuantity = json['totalSalesQuantity'] ?? 0.0;
//     totalPurchaseQuantity = json['totalPurchaseQuantity'] ?? 0.0;
//     if (json['monthlyData'] != null) {
//       monthlyData = <MonthlyData>[];
//       json['monthlyData'].forEach((v) {
//         monthlyData!.add(new MonthlyData.fromJson(v));
//       });
//     }
//     if (json['dailyTransactions'] != null) {
//       dailyTransactions = <DailyTransactions>[];
//       json['dailyTransactions'].forEach((v) {
//         dailyTransactions!.add(new DailyTransactions.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['totalSalesQuantity'] = this.totalSalesQuantity;
//     data['totalPurchaseQuantity'] = this.totalPurchaseQuantity;
//     if (this.monthlyData != null) {
//       data['monthlyData'] = this.monthlyData!.map((v) => v.toJson()).toList();
//     }
//     if (this.dailyTransactions != null) {
//       data['dailyTransactions'] =
//           this.dailyTransactions!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class MonthlyData {
//   String? month;
//   String? productType;
//   double? salesQuantity;
//   double? purchaseQuantity;

//   MonthlyData(
//       {this.month,
//       this.productType,
//       this.salesQuantity,
//       this.purchaseQuantity});

//   MonthlyData.fromJson(Map<String, dynamic> json) {
//     month = json['month'] ?? "";
//     productType = json['productType'] ?? "";
//     salesQuantity = json['salesQuantity'] ?? 0.0;
//     purchaseQuantity = json['purchaseQuantity'] ?? 0.0;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['month'] = this.month;
//     data['productType'] = this.productType;
//     data['salesQuantity'] = this.salesQuantity;
//     data['purchaseQuantity'] = this.purchaseQuantity;
//     return data;
//   }
// }

// class DailyTransactions {
//   String? date;
//   String? productType;
//   String? type;
//   double? quantity;

//   DailyTransactions({this.date, this.productType, this.type, this.quantity});

//   DailyTransactions.fromJson(Map<String, dynamic> json) {
//     date = json['date'] ?? "";
//     productType = json['productType'] ?? "";
//     type = json['type'] ?? "";
//     quantity = json['quantity'] ?? 0.0;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['date'] = this.date;
//     data['productType'] = this.productType;
//     data['type'] = this.type;
//     data['quantity'] = this.quantity;
//     return data;
//   }
// }

// // class SalesAndPurchaseNonFuelModel {
// //   double? totalSalesKl;
// //   double? totalPurchaseKl;
// //   List<MonthlyData>? monthlyData;
// //   List<DailyTransactions>? dailyTransactions;

// //   SalesAndPurchaseNonFuelModel(
// //       {this.totalSalesKl,
// //       this.totalPurchaseKl,
// //       this.monthlyData,
// //       this.dailyTransactions});

// //   SalesAndPurchaseNonFuelModel.fromJson(Map<String, dynamic> json) {
// //     totalSalesKl = json['totalSalesKl'] ?? 0.0;
// //     totalPurchaseKl = json['totalPurchaseKl'] ?? 0.0;
// //     if (json['monthlyData'] != null) {
// //       monthlyData = <MonthlyData>[];
// //       json['monthlyData'].forEach((v) {
// //         monthlyData!.add(new MonthlyData.fromJson(v));
// //       });
// //     }
// //     if (json['dailyTransactions'] != null) {
// //       dailyTransactions = <DailyTransactions>[];
// //       json['dailyTransactions'].forEach((v) {
// //         dailyTransactions!.add(new DailyTransactions.fromJson(v));
// //       });
// //     }
// //   }

// //   Map<String, dynamic> toJson() {
// //     final Map<String, dynamic> data = new Map<String, dynamic>();
// //     data['totalSalesKl'] = this.totalSalesKl;
// //     data['totalPurchaseKl'] = this.totalPurchaseKl;
// //     if (this.monthlyData != null) {
// //       data['monthlyData'] = this.monthlyData!.map((v) => v.toJson()).toList();
// //     }
// //     if (this.dailyTransactions != null) {
// //       data['dailyTransactions'] =
// //           this.dailyTransactions!.map((v) => v.toJson()).toList();
// //     }
// //     return data;
// //   }
// // }

// // class MonthlyData {
// //   String? month;
// //   String? productType;
// //   double? salesKl;
// //   double? purchaseKl;

// //   MonthlyData({this.month, this.productType, this.salesKl, this.purchaseKl});

// //   MonthlyData.fromJson(Map<String, dynamic> json) {
// //     month = json['month'] ?? "";
// //     productType = json['productType'] ?? "";
// //     salesKl = json['salesKl'] ?? 0.0;
// //     purchaseKl = json['purchaseKl'] ?? 0.0;
// //   }

// //   Map<String, dynamic> toJson() {
// //     final Map<String, dynamic> data = new Map<String, dynamic>();
// //     data['month'] = this.month;
// //     data['productType'] = this.productType;
// //     data['salesKl'] = this.salesKl;
// //     data['purchaseKl'] = this.purchaseKl;
// //     return data;
// //   }
// // }

// // class DailyTransactions {
// //   String? date;
// //   String? productType;
// //   String? type;
// //   double? quantityKl;

// //   DailyTransactions({this.date, this.productType, this.type, this.quantityKl});

// //   DailyTransactions.fromJson(Map<String, dynamic> json) {
// //     date = json['date'] ?? "";
// //     productType = json['productType'] ?? "";
// //     type = json['type'] ?? "";
// //     quantityKl = json['quantityKl'] ?? 0.0;
// //   }

// //   Map<String, dynamic> toJson() {
// //     final Map<String, dynamic> data = new Map<String, dynamic>();
// //     data['date'] = this.date;
// //     data['productType'] = this.productType;
// //     data['type'] = this.type;
// //     data['quantityKl'] = this.quantityKl;
// //     return data;
// //   }
// // }
