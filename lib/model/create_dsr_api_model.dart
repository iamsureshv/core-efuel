class SalesRegisterData {
  Sales? sales;
  List<DipDetails>? dipDetails;
  List<StockDetails>? stockDetails;

  SalesRegisterData({this.sales, this.dipDetails, this.stockDetails});

  factory SalesRegisterData.empty() => SalesRegisterData(
        sales: null,
        dipDetails: [],
        stockDetails: [],
      );

  SalesRegisterData.fromJson(Map<String, dynamic> json) {
    sales = json['sales'] != null ? new Sales.fromJson(json['sales']) : null;
    if (json['dipDetails'] != null) {
      dipDetails = <DipDetails>[];
      json['dipDetails'].forEach((v) {
        dipDetails!.add(new DipDetails.fromJson(v));
      });
    }
    if (json['stockDetails'] != null) {
      stockDetails = <StockDetails>[];
      json['stockDetails'].forEach((v) {
        stockDetails!.add(new StockDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.sales != null) {
      data['sales'] = this.sales!.toJson();
    }
    if (this.dipDetails != null) {
      data['dipDetails'] = this.dipDetails!.map((v) => v.toJson()).toList();
    }
    if (this.stockDetails != null) {
      data['stockDetails'] = this.stockDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Sales {
  String? fuelType;
  double? testingQuantity;
  double? yesterdaySales;
  double? todaysSales;
  double? cumulativeSales;

  Sales(
      {this.fuelType,
      this.testingQuantity,
      this.yesterdaySales,
      this.todaysSales,
      this.cumulativeSales});

  Sales.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    testingQuantity = json['testingQuantity'];
    yesterdaySales = json['yesterdaySales'];
    todaysSales = json['todaysSales'];
    cumulativeSales = json['cumulativeSales'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    data['testingQuantity'] = this.testingQuantity;
    data['yesterdaySales'] = this.yesterdaySales;
    data['todaysSales'] = this.todaysSales;
    data['cumulativeSales'] = this.cumulativeSales;
    return data;
  }
}

class DipDetails {
  int? tankNumber;
  double? dip;
  double? waterDip;

  DipDetails({this.tankNumber, this.dip, this.waterDip});

  DipDetails.fromJson(Map<String, dynamic> json) {
    tankNumber = json['tankNumber'];
    dip = json['dip'];
    waterDip = json['waterDip'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tankNumber'] = this.tankNumber;
    data['dip'] = this.dip;
    data['waterDip'] = this.waterDip;
    return data;
  }
}

class StockDetails {
  int? id;
  int? tankCapacity;
  double? currentStock;
  double? closingStock;
  int? petrolPumpId;
  int? tankNumber;
  double? receipt;
  double? openingStock;

  StockDetails(
      {this.id,
      this.tankCapacity,
      this.currentStock,
      this.closingStock,
      this.petrolPumpId,
      this.tankNumber,
      this.receipt,
      this.openingStock});

  StockDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    tankCapacity = json['tankCapacity'];
    currentStock = json['currentStock'];
    closingStock = json['closingStock'];
    petrolPumpId = json['petrolPumpId'];
    tankNumber = json['tankNumber'];
    receipt = json['receipt'];
    openingStock = json['openingStock'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['tankCapacity'] = this.tankCapacity;
    data['currentStock'] = this.currentStock;
    data['closingStock'] = this.closingStock;
    data['petrolPumpId'] = this.petrolPumpId;
    data['tankNumber'] = this.tankNumber;
    data['receipt'] = this.receipt;
    data['openingStock'] = this.openingStock;
    return data;
  }
}

// class SalesRegisterData {
//   final Map<String, Sales> sales;
//   final List<DipDetail> dipDetails;
//   final List<StockDetail> stockDetails;

//   SalesRegisterData({
//     required this.sales,
//     required this.dipDetails,
//     required this.stockDetails,
//   });

//   factory SalesRegisterData.empty() => SalesRegisterData(
//         sales: {},
//         dipDetails: [],
//         stockDetails: [],
//       );

//   factory SalesRegisterData.fromJson(Map<String, dynamic> json) {
//     return SalesRegisterData(
//       sales: (json['sales'] as Map<String, dynamic>).map(
//         (key, value) => MapEntry(key, Sales.fromJson(value)),
//       ),
//       dipDetails: (json['dipDetails'] as List<dynamic>)
//           .map((e) => DipDetail.fromJson(e))
//           .toList(),
//       stockDetails: (json['stockDetails'] as List<dynamic>)
//           .map((e) => StockDetail.fromJson(e))
//           .toList(),
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         'sales': sales.map((key, value) => MapEntry(key, value.toJson())),
//         'dipDetails': dipDetails.map((e) => e.toJson()).toList(),
//         'stockDetails': stockDetails.map((e) => e.toJson()).toList(),
//       };
// }

// class Sales {
//   final String fuelType;
//   final double testingQuantity;
//   final double yesterdaySales;
//   final double todaysSales;
//   final double cumulativeSales;

//   Sales({
//     required this.fuelType,
//     required this.testingQuantity,
//     required this.yesterdaySales,
//     required this.todaysSales,
//     required this.cumulativeSales,
//   });

//   factory Sales.fromJson(Map<String, dynamic> json) {
//     return Sales(
//       fuelType: json['fuelType'],
//       testingQuantity: (json['testingQuantity'] ?? 0).toDouble(),
//       yesterdaySales: (json['yesterdaySales'] ?? 0).toDouble(),
//       todaysSales: (json['todaysSales'] ?? 0).toDouble(),
//       cumulativeSales: (json['cumulativeSales'] ?? 0).toDouble(),
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         'fuelType': fuelType,
//         'testingQuantity': testingQuantity,
//         'yesterdaySales': yesterdaySales,
//         'todaysSales': todaysSales,
//         'cumulativeSales': cumulativeSales,
//       };
// }

// class DipDetail {
//   final int tankNumber;
//   final double dip;
//   final double waterDip;

//   DipDetail({
//     required this.tankNumber,
//     required this.dip,
//     required this.waterDip,
//   });

//   factory DipDetail.fromJson(Map<String, dynamic> json) {
//     return DipDetail(
//       tankNumber: json['tankNumber'],
//       dip: (json['dip'] ?? 0).toDouble(),
//       waterDip: (json['waterDip'] ?? 0).toDouble(),
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         'tankNumber': tankNumber,
//         'dip': dip,
//         'waterDip': waterDip,
//       };
// }

// class StockDetail {
//   final int? id;
//   final double? tankCapacity;
//   final double? currentStock;
//   final double? closingStock;
//   final double? openStock;
//   final int? petrolPumpId;
//   final int? tankNumber;
//   final double? receipt;
//   final double? openingStock;

//   StockDetail({
//     this.id,
//     this.tankCapacity,
//     this.currentStock,
//     this.closingStock,
//     this.openStock,
//     this.petrolPumpId,
//     this.tankNumber,
//     this.receipt,
//     this.openingStock,
//   });

//   factory StockDetail.fromJson(Map<String, dynamic> json) {
//     return StockDetail(
//       id: json['id'],
//       tankCapacity: (json['tankCapacity'] as num?)?.toDouble(),
//       currentStock: (json['currentStock'] as num?)?.toDouble(),
//       closingStock: (json['closingStock'] as num?)?.toDouble(),
//       openStock: (json['openStock'] as num?)?.toDouble(),
//       petrolPumpId: json['petrolPumpId'],
//       tankNumber: json['tankNumber'],
//       receipt: (json['receipt'] as num?)?.toDouble(),
//       openingStock: (json['openingStock'] as num?)?.toDouble(),
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         'id': id,
//         'tankCapacity': tankCapacity,
//         'currentStock': currentStock,
//         'closingStock': closingStock,
//         'openStock': openStock,
//         'petrolPumpId': petrolPumpId,
//         'tankNumber': tankNumber,
//         'receipt': receipt,
//         'openingStock': openingStock,
//       };
// }
