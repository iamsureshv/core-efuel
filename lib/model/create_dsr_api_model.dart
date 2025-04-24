class SalesEntry {
  final String fuelType;
  final List<SalesDetails> salesDetails;
  final List<DipDetails> dipDetails;
  final List<StockDetails> stockDetails;

  SalesEntry({
    required this.fuelType,
    this.salesDetails = const [],
    this.dipDetails = const [],
    this.stockDetails = const [],
  });

  factory SalesEntry.fromJson(Map<String, dynamic> json) {
    return SalesEntry(
      fuelType: json['fuelType'] as String,
      salesDetails: (json['salesDetails'] as List<dynamic>?)
              ?.map((e) => SalesDetails.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      dipDetails: (json['dipDetails'] as List<dynamic>?)
              ?.map((e) => DipDetails.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      stockDetails: (json['stockDetails'] as List<dynamic>?)
              ?.map((e) => StockDetails.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
  SalesEntry copyWith({
    String? fuelType,
    List<SalesDetails>? salesDetails,
    List<DipDetails>? dipDetails,
    List<StockDetails>? stockDetails,
  }) {
    return SalesEntry(
      fuelType: fuelType ?? this.fuelType,
      salesDetails: salesDetails ?? this.salesDetails,
      dipDetails: dipDetails ?? this.dipDetails,
      stockDetails: stockDetails ?? this.stockDetails,
    );
  }

  Map<String, dynamic> toJson() => {
        'fuelType': fuelType,
        'salesDetails': salesDetails.map((e) => e.toJson()).toList(),
        'dipDetails': dipDetails.map((e) => e.toJson()).toList(),
        'stockDetails': stockDetails.map((e) => e.toJson()).toList(),
      };
}
// class SalesEntry {
//   Sales? sales;
//   String? fuelType;

//   List<DipDetails>? dipDetails;
//   List<StockDetails>? stockDetails;

//   SalesEntry({this.fuelType, this.sales, this.dipDetails, this.stockDetails});

//   factory SalesEntry.empty() => SalesEntry(
//         fuelType: '',
//         sales: null,
//         dipDetails: [],
//         stockDetails: [],
//       );

//   SalesEntry.fromJson(Map<String, dynamic> json) {
//     fuelType = json['fuelType'] ?? "";

//     sales = json['sales'] != null ? new Sales.fromJson(json['sales']) : null;
//     if (json['dipDetails'] != null) {
//       dipDetails = <DipDetails>[];
//       json['dipDetails'].forEach((v) {
//         dipDetails!.add(new DipDetails.fromJson(v));
//       });
//     }
//     if (json['stockDetails'] != null) {
//       stockDetails = <StockDetails>[];
//       json['stockDetails'].forEach((v) {
//         stockDetails!.add(new StockDetails.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     // 'fuelType': fuelType,
//     if (this.fuelType != null) {
//       data['fuelType'] = this.sales;
//     }

//     if (this.sales != null) {
//       data['sales'] = this.sales!.toJson();
//     }
//     if (this.dipDetails != null) {
//       data['dipDetails'] = this.dipDetails!.map((v) => v.toJson()).toList();
//     }
//     if (this.stockDetails != null) {
//       data['stockDetails'] = this.stockDetails!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }

/// ✅ Add this:
//   SalesEntry copyWith({
//     Sales? sales,
//     List<DipDetails>? dipDetails,
//     List<StockDetails>? stockDetails,
//   }) {
//     return SalesEntry(
//       sales: sales ?? this.sales,
//       dipDetails: dipDetails ?? this.dipDetails,
//       stockDetails: stockDetails ?? this.stockDetails,
//     );
//   }
// }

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
  final int tankNumber;
  final double? dip;
  final double? waterDip;
  final String? dipError;
  final String? waterDipError;

  DipDetails({
    required this.tankNumber,
    this.dip,
    this.waterDip,
    this.dipError,
    this.waterDipError,
  });

  DipDetails copyWith({
    double? dip,
    double? waterDip,
    String? dipError,
    String? waterDipError,
  }) {
    return DipDetails(
      tankNumber: tankNumber,
      dip: dip ?? this.dip,
      waterDip: waterDip ?? this.waterDip,
      dipError: dipError ?? this.dipError,
      waterDipError: waterDipError ?? this.waterDipError,
    );
  }

  factory DipDetails.fromJson(Map<String, dynamic> json) {
    return DipDetails(
      tankNumber: json['tankNumber'],
      dip: (json['dip'] as num?)?.toDouble(),
      waterDip: (json['waterDip'] as num?)?.toDouble(),
      dipError: null,
      waterDipError: null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tankNumber': tankNumber,
      'dip': dip,
      'waterDip': waterDip,
    };
  }
}

class SalesDetails {
  final int tankNumber;
  final double? yesterdaySales;
  final double? todaySales;
  final double? cumulativeSales;

  final String? dipError;
  final String? waterDipError;

  SalesDetails({
    required this.tankNumber,
    this.yesterdaySales,
    this.todaySales,
    this.cumulativeSales,
    this.dipError,
    this.waterDipError,
  });

  SalesDetails copyWith({
    double? yesterdaySales,
    double? todaySales,
    double? cumulativeSales,
    String? dipError,
    String? waterDipError,
  }) {
    return SalesDetails(
      tankNumber: tankNumber,
      yesterdaySales: yesterdaySales ?? this.yesterdaySales,
      cumulativeSales: cumulativeSales ?? this.cumulativeSales,
      todaySales: todaySales ?? this.todaySales,
      dipError: dipError ?? this.dipError,
      waterDipError: waterDipError ?? this.waterDipError,
    );
  }

  factory SalesDetails.fromJson(Map<String, dynamic> json) {
    return SalesDetails(
      tankNumber: json['tankNumber'],
      yesterdaySales: (json['yesterdaySales'] as num?)?.toDouble(),
      todaySales: (json['todaySales'] as num?)?.toDouble(),
      cumulativeSales: (json['cumulativeSales'] as num?)?.toDouble(),
      dipError: null,
      waterDipError: null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tankNumber': tankNumber,
      'yesterdaySales': yesterdaySales,
      'todaySales': todaySales,
      'cumulativeSales': cumulativeSales
    };
  }
}

// class DipDetails {
//   final int tankNumber;
//   final double? dip;
//   final double? waterDip;
//   final String? dipError;
//   final String? waterDipError;

//   DipDetails({
//     this.tankNumber,
//     this.dip,
//     this.waterDip,
//     this.dipError,
//     this.waterDipError,
//   });

//   DipDetails copyWith({
//     double? dip,
//     double? waterDip,
//     String? dipError,
//     String? waterDipError,
//   }) {
//     return DipDetails(
//       tankNumber: tankNumber,
//       dip: dip ?? this.dip,
//       waterDip: waterDip ?? this.waterDip,
//       dipError: dipError,
//       waterDipError: waterDipError,
//     );
//   }

//   DipDetails.fromJson(Map<String, dynamic> json) {
//     tankNumber = json['tankNumber'];
//     dip = json['dip'];
//     waterDip = json['waterDip'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['tankNumber'] = this.tankNumber;
//     data['dip'] = this.dip;
//     data['waterDip'] = this.waterDip;
//     return data;
//   }
// }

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
