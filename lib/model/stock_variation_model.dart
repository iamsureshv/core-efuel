// class StockVariationListModel {
//   Data? data;
//   String? message;
//   String? status;

//   StockVariationListModel({this.data, this.message, this.status});

//   StockVariationListModel.fromJson(Map<String, dynamic> json) {
//     data = json['data'] != null ? new Data.fromJson(json['data']) : null;
//     message = json['message'];
//     status = json['status'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     if (this.data != null) {
//       data['data'] = this.data!.toJson();
//     }
//     data['message'] = this.message;
//     data['status'] = this.status;
//     return data;
//   }
// }

// class Data {
//   List<May2025>? may2025;

//   Data({this.may2025});

//   Data.fromJson(Map<String, dynamic> json) {
//     if (json['May-2025'] != null) {
//       may2025 = <May2025>[];
//       json['May-2025'].forEach((v) {
//         may2025!.add(new May2025.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     if (this.may2025 != null) {
//       data['May-2025'] = this.may2025!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class May2025 {
//   String? date;
//   List<MS>? mS;
//   List<HSD>? hSD;
//   List<XP95>? xP95;

//   May2025({this.date, this.mS, this.hSD, this.xP95});

//   May2025.fromJson(Map<String, dynamic> json) {
//     date = json['date'];
//     if (json['MS'] != null) {
//       mS = <MS>[];
//       json['MS'].forEach((v) {
//         mS!.add(new MS.fromJson(v));
//       });
//     }
//     if (json['HSD'] != null) {
//       hSD = <HSD>[];
//       json['HSD'].forEach((v) {
//         hSD!.add(new HSD.fromJson(v));
//       });
//     }
//     if (json['XP95'] != null) {
//       xP95 = <XP95>[];
//       json['XP95'].forEach((v) {
//         xP95!.add(new XP95.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['date'] = this.date;
//     if (this.mS != null) {
//       data['MS'] = this.mS!.map((v) => v.toJson()).toList();
//     }
//     if (this.hSD != null) {
//       data['HSD'] = this.hSD!.map((v) => v.toJson()).toList();
//     }
//     if (this.xP95 != null) {
//       data['XP95'] = this.xP95!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class MS {
//   int? tank;
//   double? currentStock;

//   MS({this.tank, this.currentStock});

//   MS.fromJson(Map<String, dynamic> json) {
//     tank = json['tank'];
//     currentStock = json['currentStock'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['tank'] = this.tank;
//     data['currentStock'] = this.currentStock;
//     return data;
//   }
// }