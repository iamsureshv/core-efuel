class YesterdaySalesCalculationModel {
  String? status;
  List<Sale>? sale;
  String? message;

  YesterdaySalesCalculationModel({this.status, this.sale, this.message});

  YesterdaySalesCalculationModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['sale'] != null) {
      sale = <Sale>[];
      json['sale'].forEach((v) {
        sale!.add(new Sale.fromJson(v));
      });
    }
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.sale != null) {
      data['sale'] = this.sale!.map((v) => v.toJson()).toList();
    }
    data['message'] = this.message;
    return data;
  }
}

class Sale {
  int? tankNumber;
  int? testingQuantity;
  double? todaysSales;
  double? cumulativeSales;

  Sale(
      {this.tankNumber,
      this.testingQuantity,
      this.todaysSales,
      this.cumulativeSales});

  Sale.fromJson(Map<String, dynamic> json) {
    tankNumber = json['tankNumber'];
    testingQuantity = json['testingQuantity']??0;
    todaysSales = json['todaysSales']??0.0;
    cumulativeSales = json['cumulativeSales']??0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tankNumber'] = this.tankNumber;
    data['testingQuantity'] = this.testingQuantity;
    data['todaysSales'] = this.todaysSales;
    data['cumulativeSales'] = this.cumulativeSales;
    return data;
  }
}


// class GetYesterdaySalesCalculationModel {
//   Sale? sale;
//   String? message;
//   String? status;

//   GetYesterdaySalesCalculationModel({this.sale, this.message, this.status});

//   GetYesterdaySalesCalculationModel.fromJson(Map<String, dynamic> json) {
//     sale = json['sale'] != null ? new Sale.fromJson(json['sale']) : null;
//     message = json['message'];
//     status = json['status'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     if (this.sale != null) {
//       data['sale'] = this.sale!.toJson();
//     }
//     data['message'] = this.message;
//     data['status'] = this.status;
//     return data;
//   }
// }

// class Sale {
//   int? id;
//   int? userId;
//   int? fuelSaleId;
//   int? nonFuelSaleId;
//   int? creditId;
//   String? saleDate;
//   int? expenseId;
//   int? paymentId;
//   int? petrolPumpId;
//   int? testingQuantity;
//   double? yesterdaySales;
//   double? todaysSales;
//   double? cumulativeSales;
//   String? fuelType;
//   String? dailySalesReport;
//   String? createdTime;
//   String? updatedTime;

//   Sale(
//       {this.id,
//       this.userId,
//       this.fuelSaleId,
//       this.nonFuelSaleId,
//       this.creditId,
//       this.saleDate,
//       this.expenseId,
//       this.paymentId,
//       this.petrolPumpId,
//       this.testingQuantity,
//       this.yesterdaySales,
//       this.todaysSales,
//       this.cumulativeSales,
//       this.fuelType,
//       this.dailySalesReport,
//       this.createdTime,
//       this.updatedTime});

//   Sale.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     userId = json['userId'];
//     fuelSaleId = json['fuelSaleId'];
//     nonFuelSaleId = json['nonFuelSaleId'];
//     creditId = json['creditId'];
//     saleDate = json['saleDate'];
//     expenseId = json['expenseId'];
//     paymentId = json['paymentId'];
//     petrolPumpId = json['petrolPumpId'];
//     testingQuantity = json['testingQuantity'];
//     yesterdaySales = json['yesterdaySales'];
//     todaysSales = json['todaysSales'];
//     cumulativeSales = json['cumulativeSales'];
//     fuelType = json['fuelType'];
//     dailySalesReport = json['dailySalesReport'];
//     createdTime = json['createdTime'];
//     updatedTime = json['updatedTime'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['userId'] = this.userId;
//     data['fuelSaleId'] = this.fuelSaleId;
//     data['nonFuelSaleId'] = this.nonFuelSaleId;
//     data['creditId'] = this.creditId;
//     data['saleDate'] = this.saleDate;
//     data['expenseId'] = this.expenseId;
//     data['paymentId'] = this.paymentId;
//     data['petrolPumpId'] = this.petrolPumpId;
//     data['testingQuantity'] = this.testingQuantity;
//     data['yesterdaySales'] = this.yesterdaySales;
//     data['todaysSales'] = this.todaysSales;
//     data['cumulativeSales'] = this.cumulativeSales;
//     data['fuelType'] = this.fuelType;
//     data['dailySalesReport'] = this.dailySalesReport;
//     data['createdTime'] = this.createdTime;
//     data['updatedTime'] = this.updatedTime;
//     return data;
//   }
// }
