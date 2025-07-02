class GetCsoReportsViewModel {
  String? status;
  String? message;
  List<CsoReportRequiredData>? csoReportRequiredData;

  GetCsoReportsViewModel(
      {this.status, this.message, this.csoReportRequiredData});

  GetCsoReportsViewModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['cso_report_required_data'] != null) {
      csoReportRequiredData = <CsoReportRequiredData>[];
      json['cso_report_required_data'].forEach((v) {
        csoReportRequiredData!.add(new CsoReportRequiredData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.csoReportRequiredData != null) {
      data['cso_report_required_data'] =
          this.csoReportRequiredData!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CsoReportRequiredData {
  String? fuelType;
  double? openingStock;
  double? receipt;
  double? total;
  double? saleStock;
  double? shortage;
  double? balance;

  CsoReportRequiredData({
    this.fuelType,
    this.openingStock,
    this.receipt,
    this.total,
    this.saleStock,
    this.shortage,
    this.balance,
  });

  CsoReportRequiredData.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'] ?? "";
    openingStock = json['openingStock'] ?? 0.0;
    receipt = json['receipt'] ?? 0.0;
    total = json['total'] ?? 0.0;
    saleStock = json['saleStock'] ?? 0.0;
    shortage = json['shortage'] ?? 0.0;
    balance = json['balance'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    data['openingStock'] = this.openingStock;
    data['receipt'] = this.receipt;
    data['total'] = this.total;
    data['saleStock'] = this.saleStock;
    data['shortage'] = this.shortage;
    data['balance'] = this.balance;

    return data;
  }
}


// class GetCsoReportsViewModel {
//   String? fuelType;
//   double? openingStock;
//   double? receipt;
//   double? total;
//   double? saleStock;
//   double? balance;
//   String? shortage;

//   GetCsoReportsViewModel({
//     this.fuelType,
//     this.openingStock,
//     this.receipt,
//     this.total,
//     this.saleStock,
//     this.balance,
//     this.shortage,
//   });

//   GetCsoReportsViewModel.fromJson(Map<String, dynamic> json) {
//     fuelType = json['fuelType'];
//     openingStock = (json['openingStock'] ?? 0).toDouble();
//     receipt = (json['receipt'] ?? 0).toDouble();
//     total = (json['total'] ?? 0).toDouble();
//     saleStock = (json['saleStock'] ?? 0).toDouble();
//     balance = (json['balance'] ?? 0).toDouble();
//     shortage = json['shortage'];
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'fuelType': fuelType,
//       'openingStock': openingStock,
//       'receipt': receipt,
//       'total': total,
//       'saleStock': saleStock,
//       'balance': balance,
//       'shortage': shortage,
//     };
//   }
// }


// // class GetCsoReportsViewModel {
// //   String? fuelType;
// //   int? openingStock;
// //   int? receipt;
// //   int? total;
// //   int? saleStock;
// //   int? balance;

// //   GetCsoReportsViewModel(
// //       {this.fuelType,
// //       this.openingStock,
// //       this.receipt,
// //       this.total,
// //       this.saleStock,
// //       this.balance});

// //   GetCsoReportsViewModel.fromJson(Map<String, dynamic> json) {
// //     fuelType = json['fuelType'];
// //     openingStock = json['openingStock'];
// //     receipt = json['receipt'];
// //     total = json['total'];
// //     saleStock = json['saleStock'];
// //     balance = json['balance'];
// //   }

// //   Map<String, dynamic> toJson() {
// //     final Map<String, dynamic> data = new Map<String, dynamic>();
// //     data['fuelType'] = this.fuelType;
// //     data['openingStock'] = this.openingStock;
// //     data['receipt'] = this.receipt;
// //     data['total'] = this.total;
// //     data['saleStock'] = this.saleStock;
// //     data['balance'] = this.balance;
// //     return data;
// //   }
// // }