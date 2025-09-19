class GetDailySalesRegisterModel {
  String? message;
  List<Fuels>? fuels;
  String? status;

  GetDailySalesRegisterModel({this.message, this.fuels, this.status});

  GetDailySalesRegisterModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['fuels'] != null) {
      fuels = <Fuels>[];
      json['fuels'].forEach((v) {
        fuels!.add(new Fuels.fromJson(v));
      });
    }
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.fuels != null) {
      data['fuels'] = this.fuels!.map((v) => v.toJson()).toList();
    }
    data['status'] = this.status;
    return data;
  }
}

class Fuels {
  String? fuelType;
  List<TankAndStock>? tankAndStock;
  List<MeterReading>? meterReading;
  List<YesterdaySale>? yesterdaySale;

  Fuels(
      {this.fuelType,
      this.tankAndStock,
      this.meterReading,
      this.yesterdaySale});

  Fuels.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'] ?? "";
    if (json['tank_and_stock'] != null) {
      tankAndStock = <TankAndStock>[];
      json['tank_and_stock'].forEach((v) {
        tankAndStock!.add(new TankAndStock.fromJson(v));
      });
    }
    if (json['meter_reading'] != null) {
      meterReading = <MeterReading>[];
      json['meter_reading'].forEach((v) {
        meterReading!.add(new MeterReading.fromJson(v));
      });
    }
    if (json['yesterday_sale'] != null) {
      yesterdaySale = <YesterdaySale>[];
      json['yesterday_sale'].forEach((v) {
        yesterdaySale!.add(new YesterdaySale.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    if (this.tankAndStock != null) {
      data['tank_and_stock'] =
          this.tankAndStock!.map((v) => v.toJson()).toList();
    }
    if (this.meterReading != null) {
      data['meter_reading'] =
          this.meterReading!.map((v) => v.toJson()).toList();
    }
    if (this.yesterdaySale != null) {
      data['yesterday_sale'] =
          this.yesterdaySale!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class TankAndStock {
  int? tankNumber;
  int? tankCapacity;
  double? currentStock;
  String? lastUpdated;

  TankAndStock(
      {this.tankNumber,
      this.tankCapacity,
      this.currentStock,
      this.lastUpdated});

  TankAndStock.fromJson(Map<String, dynamic> json) {
    tankNumber = json['tankNumber'];
    tankCapacity = json['tankCapacity'];
    currentStock = json['currentStock'];
    lastUpdated = json['lastUpdated'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tankNumber'] = this.tankNumber;
    data['tankCapacity'] = this.tankCapacity;
    data['currentStock'] = this.currentStock;
    data['lastUpdated'] = this.lastUpdated;
    return data;
  }
}

class MeterReading {
  String? unitSerialNo;
  List<Nozzles>? nozzles;

  MeterReading({this.unitSerialNo, this.nozzles});

  MeterReading.fromJson(Map<String, dynamic> json) {
    unitSerialNo = json['unitSerialNo'];
    if (json['nozzles'] != null) {
      nozzles = <Nozzles>[];
      json['nozzles'].forEach((v) {
        nozzles!.add(new Nozzles.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['unitSerialNo'] = this.unitSerialNo;
    if (this.nozzles != null) {
      data['nozzles'] = this.nozzles!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Nozzles {
  int? id;
  int? nozzleNumber;
  String? fuelType;
  double? openingNozzle;
  double? closingNozzle;
  double? saleVolume;

  Nozzles(
      {this.id,
      this.nozzleNumber,
      this.fuelType,
      this.openingNozzle,
      this.closingNozzle,
      this.saleVolume});

  Nozzles.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nozzleNumber = json['nozzleNumber'];
    fuelType = json['fuelType'];
    openingNozzle = json['openingNozzle'];
    closingNozzle = json['closingNozzle'];
    saleVolume = json['saleVolume'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['nozzleNumber'] = this.nozzleNumber;
    data['fuelType'] = this.fuelType;
    data['openingNozzle'] = this.openingNozzle;
    data['closingNozzle'] = this.closingNozzle;
    data['saleVolume'] = this.saleVolume;
    return data;
  }
}

class YesterdaySale {
  int? tankNumber;
  int? testingQuantity;
  double? todaysSales;
  double? cumulativeSales;
  double? yesterdaysSales;

  YesterdaySale(
      {this.tankNumber,
      this.testingQuantity,
      this.todaysSales,
      this.cumulativeSales,
      this.yesterdaysSales});

  YesterdaySale.fromJson(Map<String, dynamic> json) {
    tankNumber = json['tankNumber'];
    testingQuantity = json['testingQuantity'];
    todaysSales = json['todaysSales'];
    cumulativeSales = json['cumulativeSales'];
    yesterdaysSales = json['yesterdaysSales'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tankNumber'] = this.tankNumber;
    data['testingQuantity'] = this.testingQuantity;
    data['todaysSales'] = this.todaysSales;
    data['cumulativeSales'] = this.cumulativeSales;
    data['yesterdaysSales'] = this.yesterdaysSales;
    return data;
  }
}
