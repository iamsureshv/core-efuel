class DipAndStockModel {
  String? message;
  List<FuelStockLog>? fuelStockLog;
  String? status;

  DipAndStockModel({this.message, this.fuelStockLog, this.status});

  DipAndStockModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['fuel stock log'] != null) {
      fuelStockLog = <FuelStockLog>[];
      json['fuel stock log'].forEach((v) {
        fuelStockLog!.add(new FuelStockLog.fromJson(v));
      });
    }
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.fuelStockLog != null) {
      data['fuel stock log'] =
          this.fuelStockLog!.map((v) => v.toJson()).toList();
    }
    data['status'] = this.status;
    return data;
  }
}

class FuelStockLog {
  int? tankNumber;
  double? closingStock;

  FuelStockLog({this.tankNumber, this.closingStock});

  FuelStockLog.fromJson(Map<String, dynamic> json) {
    tankNumber = json['tankNumber'];
    closingStock = json['closingStock'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tankNumber'] = this.tankNumber;
    data['closingStock'] = this.closingStock;
    return data;
  }
}
