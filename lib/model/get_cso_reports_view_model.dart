import 'package:flutter/material.dart';

class GetCsoReportsViewModel {
  String? fuelType;
  double? openingStock;
  double? receipt;
  double? total;
  double? saleStock;
  double? balance;
  TextEditingController? shortage;

  GetCsoReportsViewModel({
    this.fuelType,
    this.openingStock,
    this.receipt,
    this.total,
    this.saleStock,
    this.balance,
    this.shortage,
  });

  GetCsoReportsViewModel.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    openingStock = (json['openingStock'] ?? 0).toDouble();
    receipt = (json['receipt'] ?? 0).toDouble();
    total = (json['total'] ?? 0).toDouble();
    saleStock = (json['saleStock'] ?? 0).toDouble();
    balance = (json['balance'] ?? 0).toDouble();
    shortage = json['shortage'];
  }

  Map<String, dynamic> toJson() {
    return {
      'fuelType': fuelType,
      'openingStock': openingStock,
      'receipt': receipt,
      'total': total,
      'saleStock': saleStock,
      'balance': balance,
      'shortage': shortage,
    };
  }
}


// class GetCsoReportsViewModel {
//   String? fuelType;
//   int? openingStock;
//   int? receipt;
//   int? total;
//   int? saleStock;
//   int? balance;

//   GetCsoReportsViewModel(
//       {this.fuelType,
//       this.openingStock,
//       this.receipt,
//       this.total,
//       this.saleStock,
//       this.balance});

//   GetCsoReportsViewModel.fromJson(Map<String, dynamic> json) {
//     fuelType = json['fuelType'];
//     openingStock = json['openingStock'];
//     receipt = json['receipt'];
//     total = json['total'];
//     saleStock = json['saleStock'];
//     balance = json['balance'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['fuelType'] = this.fuelType;
//     data['openingStock'] = this.openingStock;
//     data['receipt'] = this.receipt;
//     data['total'] = this.total;
//     data['saleStock'] = this.saleStock;
//     data['balance'] = this.balance;
//     return data;
//   }
// }