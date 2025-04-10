class FuelStockLevels {
  List<FuelStockList>? fuelStockList;
  String? message;

  FuelStockLevels({this.fuelStockList, this.message});

  FuelStockLevels.fromJson(Map<String, dynamic> json) {
    if (json['Fuel_stock_list'] != null) {
      fuelStockList = <FuelStockList>[];
      json['Fuel_stock_list'].forEach((v) {
        fuelStockList!.add(new FuelStockList.fromJson(v));
      });
    }
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.fuelStockList != null) {
      data['Fuel_stock_list'] =
          this.fuelStockList!.map((v) => v.toJson()).toList();
    }
    data['message'] = this.message;
    return data;
  }
}

class FuelStockList {
  int? id;
  String? fuelType;
  double? tankCapacity;
  double? stockLevel;
  int? petrolPumpId;
  String? createdTime;
  String? updatedTime;
  String? uom;

  FuelStockList(
      {this.id,
      this.fuelType,
      this.tankCapacity,
      this.stockLevel,
      this.petrolPumpId,
      this.createdTime,
      this.updatedTime,
      this.uom});

  FuelStockList.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 1;
    fuelType = json['fuelType'] ?? "";
    tankCapacity = json['tankCapacity'] ?? 0.0;
    stockLevel = json['stockLevel'] ?? 0.0;
    petrolPumpId = json['petrolPumpId'] ?? 0;
    createdTime = json['createdTime'] ?? "";
    updatedTime = json['updatedTime'] ?? "";
    uom = json['uom'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fuelType'] = this.fuelType;
    data['tankCapacity'] = this.tankCapacity;
    data['stockLevel'] = this.stockLevel;
    data['petrolPumpId'] = this.petrolPumpId;
    data['createdTime'] = this.createdTime;
    data['updatedTime'] = this.updatedTime;
    data['uom'] = this.uom;
    return data;
  }
}
