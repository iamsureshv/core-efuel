class GetAllTankAndFuelTypeModel {
  String? status;
  String? message;
  List<TankFuelList>? tankFuelList;

  GetAllTankAndFuelTypeModel({this.status, this.message, this.tankFuelList});

  GetAllTankAndFuelTypeModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['tank_fuel_list'] != null) {
      tankFuelList = <TankFuelList>[];
      json['tank_fuel_list'].forEach((v) {
        tankFuelList!.add(new TankFuelList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.tankFuelList != null) {
      data['tank_fuel_list'] =
          this.tankFuelList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class TankFuelList {
  String? fuelType;
  int? tankNumber;

  TankFuelList({this.fuelType, this.tankNumber});

  TankFuelList.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    tankNumber = json['tankNumber'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    data['tankNumber'] = this.tankNumber;
    return data;
  }
}
