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
  double? currentStock;
  int? petrolPumpId;
  String? createdTime;
  String? updatedTime;
  String? uom;
  int? tank;

  FuelStockList(
      {this.id,
      this.fuelType,
      this.tankCapacity,
      this.currentStock,
      this.petrolPumpId,
      this.createdTime,
      this.updatedTime,
      this.uom,
      this.tank});

  FuelStockList.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 1;
    fuelType = json['fuelType'] ?? "";
    tankCapacity = json['tankCapacity'] ?? 0.0;
    currentStock = json['currentStock'] ?? 0.0;
    petrolPumpId = json['petrolPumpId'] ?? 0;
    createdTime = json['createdTime'] ?? "";
    updatedTime = json['updatedTime'] ?? "";
    uom = json['uom'] ?? "";
    tank = json['tank'] ?? 0;
  }

 
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fuelType'] = this.fuelType;
    data['tankCapacity'] = this.tankCapacity;
    data['currentStock'] = this.currentStock;
    data['petrolPumpId'] = this.petrolPumpId;
    data['createdTime'] = this.createdTime;
    data['updatedTime'] = this.updatedTime;
    data['uom'] = this.uom;
    data['tank'] = this.tank;
    return data;
  }
}
