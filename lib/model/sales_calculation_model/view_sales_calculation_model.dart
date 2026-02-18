class ViewSalesCalculationModel {
  Data? data;
  String? status;

  ViewSalesCalculationModel({this.data, this.status});

  ViewSalesCalculationModel.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['status'] = this.status;
    return data;
  }
}

class Data {
  List<DispensingUnitSalesDetailResponses>? dispensingUnitSalesDetailResponses;
  List<ClosingVolumeResponses>? closingVolumeResponses;

  Data({this.dispensingUnitSalesDetailResponses, this.closingVolumeResponses});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['dispensingUnitSalesDetailResponses'] != null) {
      dispensingUnitSalesDetailResponses =
          <DispensingUnitSalesDetailResponses>[];
      json['dispensingUnitSalesDetailResponses'].forEach((v) {
        dispensingUnitSalesDetailResponses!
            .add(new DispensingUnitSalesDetailResponses.fromJson(v));
      });
    }
    if (json['closingVolumeResponses'] != null) {
      closingVolumeResponses = <ClosingVolumeResponses>[];
      json['closingVolumeResponses'].forEach((v) {
        closingVolumeResponses!.add(new ClosingVolumeResponses.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.dispensingUnitSalesDetailResponses != null) {
      data['dispensingUnitSalesDetailResponses'] = this
          .dispensingUnitSalesDetailResponses!
          .map((v) => v.toJson())
          .toList();
    }
    if (this.closingVolumeResponses != null) {
      data['closingVolumeResponses'] =
          this.closingVolumeResponses!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DispensingUnitSalesDetailResponses {
  String? receiptCopy;
  String? receiptCopyFilePath;
  String? date;
  String? time;
  String? dispensingUnit;
  List<DispensingUnitSales>? dispensingUnitSales;
    String? fuelType;

  DispensingUnitSalesDetailResponses(
      {this.receiptCopy,
      this.receiptCopyFilePath,
      this.date,
      this.time,
      this.dispensingUnit,
      this.dispensingUnitSales , this.fuelType});

  DispensingUnitSalesDetailResponses.fromJson(Map<String, dynamic> json) {
    receiptCopy = json['receiptCopy'];
    receiptCopyFilePath = json['receiptCopyFilePath'];
    date = json['date'];
    time = json['time'];
    dispensingUnit = json['dispensingUnit'];
    fuelType = json['fuelType'];
    if (json['dispensingUnitSales'] != null) {
      dispensingUnitSales = <DispensingUnitSales>[];
      json['dispensingUnitSales'].forEach((v) {
        dispensingUnitSales!.add(new DispensingUnitSales.fromJson(v));
      });
    }
  }

  // Map<String, dynamic> toJson() {
  //   final Map<String, dynamic> data = new Map<String, dynamic>();
  //   data['receiptCopy'] = this.receiptCopy;
  //   data['receiptCopyFilePath'] = this.receiptCopyFilePath;
  //   data['date'] = this.date;
  //   data['time'] = this.time;
  //   data['dispensingUnit'] = this.dispensingUnit;
  //   if (this.dispensingUnitSales != null) {
  //     data['dispensingUnitSales'] =
  //         this.dispensingUnitSales!.map((v) => v.toJson()).toList();
  //   }
  //   return data;
  // }
  Map<String, dynamic> toJson() {
  final Map<String, dynamic> data = {};
  data['receiptCopy'] = this.receiptCopy;
  data['receiptCopyFilePath'] = this.receiptCopyFilePath;
  data['date'] = this.date;
  data['time'] = this.time;
  data['dispensingUnit'] = this.dispensingUnit;
  data['fuelType'] = this.fuelType; // ✅ add this
  if (this.dispensingUnitSales != null) {
    data['dispensingUnitSales'] =
        this.dispensingUnitSales!.map((v) => v.toJson()).toList();
  }
  return data;
}

}
class DispensingUnitSales {
  int? nozzleId;
  int? nozzleNumber;
  double? openingNozzleReading;
  double? closingNozzleReading;
  double? fuelPrice;
  double? salesVolume;
  double? salesAmount;
  String? fuelType; // <-- Add this line

  DispensingUnitSales({
    this.nozzleId,
    this.nozzleNumber,
    this.openingNozzleReading,
    this.closingNozzleReading,
    this.fuelPrice,
    this.salesVolume,
    this.salesAmount,
    this.fuelType, // <-- optional in constructor
  });

  DispensingUnitSales.fromJson(Map<String, dynamic> json) {
    nozzleId = json['nozzleId'];
    nozzleNumber = json['nozzleNumber'];
    openingNozzleReading = json['openingNozzleReading'];
    closingNozzleReading = json['closingNozzleReading'];
    fuelPrice = json['fuelPrice'];
    salesVolume = json['salesVolume'];
    salesAmount = json['salesAmount'];
    fuelType = json['fuelType']; // <-- load from JSON if exists
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['nozzleId'] = nozzleId;
    data['nozzleNumber'] = nozzleNumber;
    data['openingNozzleReading'] = openingNozzleReading;
    data['closingNozzleReading'] = closingNozzleReading;
    data['fuelPrice'] = fuelPrice;
    data['salesVolume'] = salesVolume;
    data['salesAmount'] = salesAmount;
    data['fuelType'] = fuelType; // <-- include in JSON
    return data;
  }
}


class ClosingVolumeResponses {
  String? fuelType;
  List<int>? fuelStockIds;
  List<double?>? closingVolume;
  List<int>? tankNumbers;

  ClosingVolumeResponses(
      {this.fuelType, this.fuelStockIds, this.closingVolume, this.tankNumbers});

  ClosingVolumeResponses.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    fuelStockIds =
        (json['fuelStockIds'] as List<dynamic>?)?.map((e) => e as int).toList();

    closingVolume = (json['closingVolume'] as List<dynamic>?)
        ?.map((e) => e == null ? null : (e is num ? e.toDouble() : null))
        .toList()
        ?.cast<double?>();

    tankNumbers =
        (json['tankNumbers'] as List<dynamic>?)?.map((e) => e as int).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['fuelType'] = fuelType;
    data['fuelStockIds'] = fuelStockIds;
    data['closingVolume'] = closingVolume;
    data['tankNumbers'] = tankNumbers;
    return data;
  }
}

class SalesCalculationState {
  final List<String> unitTabs;
  final List<DispensingUnitSalesDetailResponses> unitResponses;
  final List<ClosingVolumeResponses> closingResponses;

  SalesCalculationState({
    this.unitTabs = const [],
    this.unitResponses = const [],
    this.closingResponses = const [],
  });

  SalesCalculationState copyWith({
    List<String>? unitTabs,
    List<DispensingUnitSalesDetailResponses>? unitResponses,
    List<ClosingVolumeResponses>? closingResponses,
  }) {
    return SalesCalculationState(
      unitTabs: unitTabs ?? this.unitTabs,
      unitResponses: unitResponses ?? this.unitResponses,
      closingResponses: closingResponses ?? this.closingResponses,
    );
  }
}
