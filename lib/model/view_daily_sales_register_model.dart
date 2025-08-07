// class ViewDailySalesRegisterModel {
//   int? id;
//   String? dailySalesReport;
//   String? saleDate;
//   String? createdBy;
//   List<FuelTypes>? fuelTypes;

//   ViewDailySalesRegisterModel(
//       {this.id,
//       this.dailySalesReport,
//       this.saleDate,
//       this.createdBy,
//       this.fuelTypes});

//   ViewDailySalesRegisterModel.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     dailySalesReport = json['dailySalesReport'];
//     saleDate = json['saleDate'];
//     createdBy = json['createdBy'];
//     if (json['fuelTypes'] != null) {
//       fuelTypes = <FuelTypes>[];
//       json['fuelTypes'].forEach((v) {
//         fuelTypes!.add(new FuelTypes.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['dailySalesReport'] = this.dailySalesReport;
//     data['saleDate'] = this.saleDate;
//     data['createdBy'] = this.createdBy;
//     if (this.fuelTypes != null) {
//       data['fuelTypes'] = this.fuelTypes!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class FuelTypes {
//   String? group;
//   List<DipLists>? dipLists;
//   List<StockList>? stockList;
//   List<MeterList>? meterList;
//   List<SalesList>? salesList;

//   FuelTypes(
//       {this.group,
//       this.dipLists,
//       this.stockList,
//       this.meterList,
//       this.salesList});

//   FuelTypes.fromJson(Map<String, dynamic> json) {
//     group = json['group'];
//     if (json['dipLists'] != null) {
//       dipLists = <DipLists>[];
//       json['dipLists'].forEach((v) {
//         dipLists!.add(new DipLists.fromJson(v));
//       });
//     }
//     if (json['stockList'] != null) {
//       stockList = <StockList>[];
//       json['stockList'].forEach((v) {
//         stockList!.add(new StockList.fromJson(v));
//       });
//     }
//     if (json['meterList'] != null) {
//       meterList = <MeterList>[];
//       json['meterList'].forEach((v) {
//         meterList!.add(new MeterList.fromJson(v));
//       });
//     }
//     if (json['salesList'] != null) {
//       salesList = <SalesList>[];
//       json['salesList'].forEach((v) {
//         salesList!.add(new SalesList.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['group'] = this.group;
//     if (this.dipLists != null) {
//       data['dipLists'] = this.dipLists!.map((v) => v.toJson()).toList();
//     }
//     if (this.stockList != null) {
//       data['stockList'] = this.stockList!.map((v) => v.toJson()).toList();
//     }
//     if (this.meterList != null) {
//       data['meterList'] = this.meterList!.map((v) => v.toJson()).toList();
//     }
//     if (this.salesList != null) {
//       data['salesList'] = this.salesList!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class StockList {
//   double? openingStock;
//   double? receipt;
//   double? totalStock;

//   StockList({
//     this.openingStock,
//     this.receipt,
//     this.totalStock,
//   });

//   StockList.fromJson(Map<String, dynamic> json) {
//     openingStock = (json['openingStock'] as num?)?.toDouble();
//     receipt = (json['receipt'] as num?)?.toDouble();
//     totalStock = (json['totalStock'] as num?)?.toDouble();
//   }

//   Map<String, dynamic> toJson() => {
//         'openingStock': openingStock,
//         'receipt': receipt,
//         'totalStock': totalStock,
//       };
// }

// class DipLists {
//   double? dip;

//   double? waterDip;

//   DipLists({this.dip, this.waterDip});

//   DipLists.fromJson(Map<String, dynamic> json) {
//     dip = json['dip'] ?? 0.0;
//     waterDip = json['waterDip'] ?? 0.0;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['dip'] = this.dip;
//     data['waterDip'] = this.waterDip;
//     return data;
//   }
// }

// class MeterList {
//   String? dispensingUnitSNo;
//   List<Nozzles>? nozzles;

//   MeterList({this.dispensingUnitSNo, this.nozzles});

//   MeterList.fromJson(Map<String, dynamic> json) {
//     dispensingUnitSNo = json['dispensingUnitSNo'];
//     if (json['nozzles'] != null) {
//       nozzles = <Nozzles>[];
//       json['nozzles'].forEach((v) {
//         nozzles!.add(new Nozzles.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['dispensingUnitSNo'] = this.dispensingUnitSNo;
//     if (this.nozzles != null) {
//       data['nozzles'] = this.nozzles!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class Nozzles {
//   int? id;
//   int? nozzleId;
//   double? openingReading;
//   double? closingReading;
//   String? date;
//   double? saleAmount;
//   double? saleVolume;
//   int? fuelSaleId;
//   String? createdTime;
//   String? updatedTime;
//   Nozzle? nozzle;

//   Nozzles(
//       {this.id,
//       this.nozzleId,
//       this.openingReading,
//       this.closingReading,
//       this.date,
//       this.saleAmount,
//       this.saleVolume,
//       this.fuelSaleId,
//       this.createdTime,
//       this.updatedTime,
//       this.nozzle});

//   Nozzles.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     nozzleId = json['nozzleId'];
//     openingReading = json['openingReading'];
//     closingReading = json['closingReading'];
//     date = json['date'];
//     saleAmount = json['saleAmount'];
//     saleVolume = json['saleVolume'];
//     fuelSaleId = json['fuelSaleId'];
//     createdTime = json['createdTime'];
//     updatedTime = json['updatedTime'];
//     nozzle =
//         json['nozzle'] != null ? new Nozzle.fromJson(json['nozzle']) : null;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['nozzleId'] = this.nozzleId;
//     data['openingReading'] = this.openingReading;
//     data['closingReading'] = this.closingReading;
//     data['date'] = this.date;
//     data['saleAmount'] = this.saleAmount;
//     data['saleVolume'] = this.saleVolume;
//     data['fuelSaleId'] = this.fuelSaleId;
//     data['createdTime'] = this.createdTime;
//     data['updatedTime'] = this.updatedTime;
//     if (this.nozzle != null) {
//       data['nozzle'] = this.nozzle!.toJson();
//     }
//     return data;
//   }
// }

// class Nozzle {
//   int? id;
//   int? nozzleNumber;
//   String? fuelType;
//   int? dispensingUnitId;
//   String? createdTime;
//   String? updatedTime;

//   Nozzle(
//       {this.id,
//       this.nozzleNumber,
//       this.fuelType,
//       this.dispensingUnitId,
//       this.createdTime,
//       this.updatedTime});

//   Nozzle.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     nozzleNumber = json['nozzleNumber'];
//     fuelType = json['fuelType'];
//     dispensingUnitId = json['dispensingUnitId'];
//     createdTime = json['createdTime'];
//     updatedTime = json['updatedTime'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['nozzleNumber'] = this.nozzleNumber;
//     data['fuelType'] = this.fuelType;
//     data['dispensingUnitId'] = this.dispensingUnitId;
//     data['createdTime'] = this.createdTime;
//     data['updatedTime'] = this.updatedTime;
//     return data;
//   }
// }

// class SalesList {
//   int? testingQuantity;
//   double? todaysSales;
//   double? cumulativeSales;
//   // int? testingQuantity;
//   // int? todaysSales;
//   // double? cumulativeSales;

//   SalesList({this.testingQuantity, this.todaysSales, this.cumulativeSales});

//   SalesList.fromJson(Map<String, dynamic> json) {
//     testingQuantity = json['testingQuantity'];
//     todaysSales = json['todaysSales'];
//     cumulativeSales = json['cumulativeSales'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['testingQuantity'] = this.testingQuantity;
//     data['todaysSales'] = this.todaysSales;
//     data['cumulativeSales'] = this.cumulativeSales;
//     return data;
//   }
// }

class ViewDailySalesRegisterModel {
  int? id;
  String? dailySalesReport;
  String? saleDate;
  String? createdBy;
  List<FuelTypes>? fuelTypes;

  ViewDailySalesRegisterModel(
      {this.id,
      this.dailySalesReport,
      this.saleDate,
      this.createdBy,
      this.fuelTypes});

  ViewDailySalesRegisterModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    dailySalesReport = json['dailySalesReport'];
    saleDate = json['saleDate'];
    createdBy = json['createdBy'];
    if (json['fuelTypes'] != null) {
      fuelTypes = <FuelTypes>[];
      json['fuelTypes'].forEach((v) {
        fuelTypes!.add(new FuelTypes.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['dailySalesReport'] = this.dailySalesReport;
    data['saleDate'] = this.saleDate;
    data['createdBy'] = this.createdBy;
    if (this.fuelTypes != null) {
      data['fuelTypes'] = this.fuelTypes!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FuelTypes {
  String? group;
  List<DipLists>? dipLists;
  List<StockList>? stockList;
  List<MeterList>? meterList;
  List<SalesList>? salesList;

  FuelTypes(
      {this.group,
      this.dipLists,
      this.stockList,
      this.meterList,
      this.salesList});

  FuelTypes.fromJson(Map<String, dynamic> json) {
    group = json['group'];
    if (json['dipLists'] != null) {
      dipLists = <DipLists>[];
      json['dipLists'].forEach((v) {
        dipLists!.add(new DipLists.fromJson(v));
      });
    }
    if (json['stockList'] != null) {
      stockList = <StockList>[];
      json['stockList'].forEach((v) {
        stockList!.add(new StockList.fromJson(v));
      });
    }
    if (json['meterList'] != null) {
      meterList = <MeterList>[];
      json['meterList'].forEach((v) {
        meterList!.add(new MeterList.fromJson(v));
      });
    }

    if (json['salesList'] != null) {
      salesList = <SalesList>[];
      json['salesList'].forEach((v) {
        salesList!.add(new SalesList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['group'] = this.group;
    if (this.dipLists != null) {
      data['dipLists'] = this.dipLists!.map((v) => v.toJson()).toList();
    }
    if (this.stockList != null) {
      data['stockList'] = this.stockList!.map((v) => v.toJson()).toList();
    }
    if (this.meterList != null) {
      data['meterList'] = this.meterList!.map((v) => v.toJson()).toList();
    }
    if (this.salesList != null) {
      data['salesList'] = this.salesList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DipLists {
  int? tankNumber;
  int? id;
  double? dip;
  double? waterDip;

  DipLists({this.tankNumber, this.id, this.dip, this.waterDip});

  DipLists.fromJson(Map<String, dynamic> json) {
    tankNumber = json['tankNumber'];
    id = json['id'];
    dip = json['dip'];
    waterDip = json['waterDip'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tankNumber'] = this.tankNumber;
    data['id'] = this.id;
    data['dip'] = this.dip;
    data['waterDip'] = this.waterDip;
    return data;
  }
}

class StockList {
  int? tankNumber;
  double? openingStock;
  double? receipt;
  double? closingStock;

  StockList(
      {this.tankNumber, this.openingStock, this.receipt, this.closingStock});

  StockList.fromJson(Map<String, dynamic> json) {
    tankNumber = json['tankNumber'];
    openingStock = json['openingStock'];
    receipt = json['receipt'];
    closingStock = json['closingStock'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tankNumber'] = this.tankNumber;
    data['openingStock'] = this.openingStock;
    data['receipt'] = this.receipt;
    data['closingStock'] = this.closingStock;
    return data;
  }
}

class MeterList {
  String? dispensingUnitSNo;
  List<Nozzles>? nozzles;

  MeterList({this.dispensingUnitSNo, this.nozzles});

  MeterList.fromJson(Map<String, dynamic> json) {
    dispensingUnitSNo = json['dispensingUnitSNo'];
    if (json['nozzles'] != null) {
      nozzles = <Nozzles>[];
      json['nozzles'].forEach((v) {
        nozzles!.add(new Nozzles.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['dispensingUnitSNo'] = this.dispensingUnitSNo;
    if (this.nozzles != null) {
      data['nozzles'] = this.nozzles!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Nozzles {
  int? id;
  int? nozzleId;
  double? openingReading;
  double? closingReading;
  String? date;
  double? saleAmount;
  double? saleVolume;
  int? fuelSaleId;
  String? createdTime;
  String? updatedTime;
  Nozzle? nozzle;

  Nozzles(
      {this.id,
      this.nozzleId,
      this.openingReading,
      this.closingReading,
      this.date,
      this.saleAmount,
      this.saleVolume,
      this.fuelSaleId,
      this.createdTime,
      this.updatedTime,
      this.nozzle});

  Nozzles.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nozzleId = json['nozzleId'];
    openingReading = json['openingReading'];
    closingReading = json['closingReading'];
    date = json['date'];
    saleAmount = json['saleAmount'];
    saleVolume = json['saleVolume'];
    fuelSaleId = json['fuelSaleId'];
    createdTime = json['createdTime'];
    updatedTime = json['updatedTime'];
    nozzle =
        json['nozzle'] != null ? new Nozzle.fromJson(json['nozzle']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['nozzleId'] = this.nozzleId;
    data['openingReading'] = this.openingReading;
    data['closingReading'] = this.closingReading;
    data['date'] = this.date;
    data['saleAmount'] = this.saleAmount;
    data['saleVolume'] = this.saleVolume;
    data['fuelSaleId'] = this.fuelSaleId;
    data['createdTime'] = this.createdTime;
    data['updatedTime'] = this.updatedTime;
    if (this.nozzle != null) {
      data['nozzle'] = this.nozzle!.toJson();
    }
    return data;
  }
}

class Nozzle {
  int? id;
  int? nozzleNumber;
  String? fuelType;
  int? dispensingUnitId;
  String? createdTime;
  String? updatedTime;

  Nozzle(
      {this.id,
      this.nozzleNumber,
      this.fuelType,
      this.dispensingUnitId,
      this.createdTime,
      this.updatedTime});

  Nozzle.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nozzleNumber = json['nozzleNumber'];
    fuelType = json['fuelType'];
    dispensingUnitId = json['dispensingUnitId'];
    createdTime = json['createdTime'];
    updatedTime = json['updatedTime'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['nozzleNumber'] = this.nozzleNumber;
    data['fuelType'] = this.fuelType;
    data['dispensingUnitId'] = this.dispensingUnitId;
    data['createdTime'] = this.createdTime;
    data['updatedTime'] = this.updatedTime;
    return data;
  }
}

class SalesList {
  int? tankNumber;
  int? testingQuantity;
  double? todaysSales;
  double? cumulativeSales;

  SalesList(
      {this.tankNumber,
      this.testingQuantity,
      this.todaysSales,
      this.cumulativeSales});

  SalesList.fromJson(Map<String, dynamic> json) {
    tankNumber = json['tankNumber'];
    testingQuantity = json['testingQuantity'];
    todaysSales = json['todaysSales'];
    cumulativeSales = json['cumulativeSales'];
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
