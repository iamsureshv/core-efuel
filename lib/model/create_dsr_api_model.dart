class SalesEntry {
  final String fuelType;
  final List<SalesDetails> sales;
  final List<DipDetails> dipDetails;
  final List<StockDetails> stockDetails;
  final String dailySalesReportImage; // Path or URL of the image

  SalesEntry({
    required this.fuelType,
    this.sales = const [],
    this.dipDetails = const [],
    this.stockDetails = const [],
    this.dailySalesReportImage = '',
  });

  factory SalesEntry.fromJson(Map<String, dynamic> json) {
    return SalesEntry(
      fuelType: json['fuelType'] as String,
      dailySalesReportImage: json['dailySalesReportImage'] as String? ?? '',
      sales: (json['sales'] as List<dynamic>?)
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
    List<SalesDetails>? sales,
    List<DipDetails>? dipDetails,
    List<StockDetails>? stockDetails,
    String? dailySalesReportImage,
  }) {
    return SalesEntry(
      fuelType: fuelType ?? this.fuelType,
      sales: sales ?? this.sales,
      dipDetails: dipDetails ?? this.dipDetails,
      stockDetails: stockDetails ?? this.stockDetails,
      dailySalesReportImage:
          dailySalesReportImage ?? this.dailySalesReportImage,
    );
  }

  Map<String, dynamic> toJson() => {
        'fuelType': fuelType,
        'dailySalesReportImage': dailySalesReportImage,
        'sales': sales.map((e) => e.toJson()).toList(),
        'dipDetails': dipDetails.map((e) => e.toJson()).toList(),
        'stockDetails': stockDetails.map((e) => e.toJson()).toList(),
      };
}

// class SalesEntry {
//   final String fuelType;
//   final List<SalesDetails> sales;
//   final List<DipDetails> dipDetails;
//   final List<StockDetails> stockDetails;
//   final String dailySalesReportImage;
//   // final String?   image: ref.read(fuelTypeImageProvider)[fuel.fuelType], // ← this line

//   SalesEntry({
//     required this.fuelType,
//     this.sales = const [],
//     this.dipDetails = const [],
//     this.stockDetails = const [],
//     this.dailySalesReportImage = '',
//   });

//   factory SalesEntry.fromJson(Map<String, dynamic> json) {
//     return SalesEntry(
//       fuelType: json['fuelType'] as String,
//       dailySalesReportImage: json['dailySalesReportImage'] as String,
//       sales: (json['sales'] as List<dynamic>?)
//               ?.map((e) => SalesDetails.fromJson(e as Map<String, dynamic>))
//               .toList() ??
//           [],
//       dipDetails: (json['dipDetails'] as List<dynamic>?)
//               ?.map((e) => DipDetails.fromJson(e as Map<String, dynamic>))
//               .toList() ??
//           [],
//       stockDetails: (json['stockDetails'] as List<dynamic>?)
//               ?.map((e) => StockDetails.fromJson(e as Map<String, dynamic>))
//               .toList() ??
//           [],
//     );
//   }
//   SalesEntry copyWith({
//     String? fuelType,
//     List<SalesDetails>? sales,
//     List<DipDetails>? dipDetails,
//     List<StockDetails>? stockDetails,
//     String? dailySalesReportImage,
//   }) {
//     return SalesEntry(
//       fuelType: fuelType ?? this.fuelType,
//       sales: sales ?? this.sales,
//       dipDetails: dipDetails ?? this.dipDetails,
//       stockDetails: stockDetails ?? this.stockDetails,
//       dailySalesReportImage:
//           dailySalesReportImage ?? this.dailySalesReportImage,
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         'fuelType': fuelType,
//         'dailySalesReportImage'
//         'sales': sales.map((e) => e.toJson()).toList(),
//         'dipDetails': dipDetails.map((e) => e.toJson()).toList(),
//         'stockDetails': stockDetails.map((e) => e.toJson()).toList(),
//       };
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
  final double? testingQuantity;

  final double? todaysSales;
  final double? cumulativeSales;

  final String? dipError;
  final String? waterDipError;

  SalesDetails({
    required this.tankNumber,
    this.yesterdaySales,
    this.todaysSales,
    this.testingQuantity,
    this.cumulativeSales,
    this.dipError,
    this.waterDipError,
  });

  SalesDetails copyWith({
    double? yesterdaySales,
    double? todaysSales,
    double? testingQuantity,
    double? cumulativeSales,
    String? dipError,
    String? waterDipError,
  }) {
    return SalesDetails(
      tankNumber: tankNumber,
      yesterdaySales: yesterdaySales ?? this.yesterdaySales,
      testingQuantity: testingQuantity ?? this.testingQuantity,
      cumulativeSales: cumulativeSales ?? this.cumulativeSales,
      todaysSales: todaysSales ?? this.todaysSales,
      dipError: dipError ?? this.dipError,
      waterDipError: waterDipError ?? this.waterDipError,
    );
  }

  factory SalesDetails.fromJson(Map<String, dynamic> json) {
    return SalesDetails(
      tankNumber: json['tankNumber'],
      yesterdaySales: (json['yesterdaySales'] as num?)?.toDouble(),
      testingQuantity: (json['testingQuantity'] as num?)?.toDouble(),
      todaysSales: (json['todaysSales'] as num?)?.toDouble(),
      cumulativeSales: (json['cumulativeSales'] as num?)?.toDouble(),
      dipError: null,
      waterDipError: null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tankNumber': tankNumber,
      'yesterdaySales': yesterdaySales,
      'testingQuantity': testingQuantity,
      'todaysSales': todaysSales,
      'cumulativeSales': cumulativeSales
    };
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
