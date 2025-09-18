class FuelStockLogResponse {
  List<StockVeriationData>? data;
  String? message;
  String? status;

  FuelStockLogResponse({this.data, this.message, this.status});

  FuelStockLogResponse.fromJson(Map<String, dynamic> json) {
    data = json["data"] == null
        ? null
        : (json["data"] as List)
            .map((e) => StockVeriationData.fromJson(e))
            .toList();
    message = json["message"];
    status = json["status"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    if (data != null) {
      _data["data"] = data?.map((e) => e.toJson()).toList();
    }
    _data["message"] = message;
    _data["status"] = status;
    return _data;
  }
}

class StockVeriationData {
  String? monthYear;
  List<StockLeveldata>? stockLeveldata;

  StockVeriationData({this.monthYear, this.stockLeveldata});

  StockVeriationData.fromJson(Map<String, dynamic> json) {
    monthYear = json["monthYear"];
    stockLeveldata = json["stockLeveldata"] == null
        ? null
        : (json["stockLeveldata"] as List)
            .map((e) => StockLeveldata.fromJson(e))
            .toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["monthYear"] = monthYear;
    if (stockLeveldata != null) {
      _data["stockLeveldata"] = stockLeveldata?.map((e) => e.toJson()).toList();
    }
    return _data;
  }
}

class StockLeveldata {
  String? date;
  List<FuelDetails>? fuelDetails;

  StockLeveldata({this.date, this.fuelDetails});

  StockLeveldata.fromJson(Map<String, dynamic> json) {
    date = json["date"];
    fuelDetails = json["fuelDetails"] == null
        ? null
        : (json["fuelDetails"] as List)
            .map((e) => FuelDetails.fromJson(e))
            .toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["date"] = date;
    if (fuelDetails != null) {
      _data["fuelDetails"] = fuelDetails?.map((e) => e.toJson()).toList();
    }
    return _data;
  }
}

class FuelDetails {
  String? fuelType;
  List<Tanks>? tanks;

  FuelDetails({this.fuelType, this.tanks});

  FuelDetails.fromJson(Map<String, dynamic> json) {
    fuelType = json["fuelType"];
    tanks = json["tanks"] == null
        ? null
        : (json["tanks"] as List).map((e) => Tanks.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["fuelType"] = fuelType;
    if (tanks != null) {
      _data["tanks"] = tanks?.map((e) => e.toJson()).toList();
    }
    return _data;
  }
}

class Tanks {
  int? tank;
  double? variation;

  Tanks({this.tank, this.variation});

  Tanks.fromJson(Map<String, dynamic> json) {
    tank = json["tank"];
    variation = json["variation"] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["tank"] = tank;
    _data["variation"] = variation;
    return _data;
  }
}
