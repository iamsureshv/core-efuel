// class DashboardProfitAndLossModel {
//   String? status;
//   List<Data>? data;
//   String? message;

//   DashboardProfitAndLossModel({this.status, this.data, this.message});

//   DashboardProfitAndLossModel.fromJson(Map<String, dynamic> json) {
//     status = json['status'];
//     if (json['data'] != null) {
//       data = <Data>[];
//       json['data'].forEach((v) {
//         data!.add(new Data.fromJson(v));
//       });
//     }
//     message = json['message'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['status'] = this.status;
//     if (this.data != null) {
//       data['data'] = this.data!.map((v) => v.toJson()).toList();
//     }
//     data['message'] = this.message;
//     return data;
//   }
// }

// class Data {
//   String? monthYear;
//   ProfitLossData? profitLossData;

//   Data({this.monthYear, this.profitLossData});

//   Data.fromJson(Map<String, dynamic> json) {
//     monthYear = json['monthYear'];
//     profitLossData = json['profitLossData'] != null
//         ? new ProfitLossData.fromJson(json['profitLossData'])
//         : null;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['monthYear'] = this.monthYear;
//     if (this.profitLossData != null) {
//       data['profitLossData'] = this.profitLossData!.toJson();
//     }
//     return data;
//   }
// }

// class ProfitLossData {
//   double? totalFuelRevenue;
//   double? totalNonFuelRevenue;
//   double? profitLoss;
//   double? miscellaneous;
//   double? totalExpense;
//   double? dealerMargin;

//   ProfitLossData(
//       {this.totalFuelRevenue,
//       this.totalNonFuelRevenue,
//       this.profitLoss,
//       this.miscellaneous,
//       this.totalExpense,
//       this.dealerMargin});

//   ProfitLossData.fromJson(Map<String, dynamic> json) {
//     totalFuelRevenue = json['totalFuelRevenue'] ?? 0.0;
//     totalNonFuelRevenue = json['totalNonFuelRevenue'] ?? 0.0;
//     profitLoss = json['profitLoss'] ?? 0.0;
//     miscellaneous = json['miscellaneous'] ?? 0.0;
//     totalExpense = json['totalExpense'] ?? 0.0;
//     dealerMargin = json['dealerMargin'] ?? 0.0;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['totalFuelRevenue'] = totalFuelRevenue;
//     data['totalNonFuelRevenue'] = totalNonFuelRevenue;
//     data['profitLoss'] = profitLoss;
//     data['miscellaneous'] = miscellaneous;
//     data['totalExpense'] = totalExpense;
//     data['dealerMargin'] = dealerMargin;
//     return data;
//   }
// }

class DashboardProfitAndLossModel {
  String? status;
  String? message;
  List<Data>? data;

  DashboardProfitAndLossModel({this.status, this.message, this.data});

  DashboardProfitAndLossModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  String? monthYear;
  ProfitLossData? profitLossData;

  Data({this.monthYear, this.profitLossData});

  Data.fromJson(Map<String, dynamic> json) {
    monthYear = json['monthYear'];
    profitLossData = json['profitLossData'] != null
        ? new ProfitLossData.fromJson(json['profitLossData'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['monthYear'] = this.monthYear;
    if (this.profitLossData != null) {
      data['profitLossData'] = this.profitLossData!.toJson();
    }
    return data;
  }
}

class ProfitLossData {
  double? totalNonFuelRevenue;
  double? totalExpense;
  double? totalFuelRevenue;
  double? dealerMargin;
  double? profitLoss;
  double? miscellaneous;

  ProfitLossData(
      {this.totalNonFuelRevenue,
      this.totalExpense,
      this.totalFuelRevenue,
      this.dealerMargin,
      this.profitLoss,
      this.miscellaneous});

  ProfitLossData.fromJson(Map<String, dynamic> json) {
    totalNonFuelRevenue = json['totalNonFuelRevenue'];
    totalExpense = json['totalExpense'];
    totalFuelRevenue = json['totalFuelRevenue'];
    dealerMargin = json['dealerMargin'];
    profitLoss = json['profitLoss'];
    miscellaneous = json['miscellaneous'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['totalNonFuelRevenue'] = this.totalNonFuelRevenue;
    data['totalExpense'] = this.totalExpense;
    data['totalFuelRevenue'] = this.totalFuelRevenue;
    data['dealerMargin'] = this.dealerMargin;
    data['profitLoss'] = this.profitLoss;
    data['miscellaneous'] = this.miscellaneous;
    return data;
  }
}
