class GetAllTankAndFuelTypeModel {
  List<TankFuelList>? tankFuelList;
  String? message;
  String? status;

  GetAllTankAndFuelTypeModel({this.tankFuelList, this.message, this.status});

  GetAllTankAndFuelTypeModel.fromJson(Map<String, dynamic> json) {
    if (json['tank_fuel_list'] != null) {
      tankFuelList = <TankFuelList>[];
      json['tank_fuel_list'].forEach((v) {
        tankFuelList!.add(new TankFuelList.fromJson(v));
      });
    }
    message = json['message'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.tankFuelList != null) {
      data['tank_fuel_list'] =
          this.tankFuelList!.map((v) => v.toJson()).toList();
    }
    data['message'] = this.message;
    data['status'] = this.status;
    return data;
  }
}

class TankFuelList {
  String? fuelType;
  List<TankFuel>? tanks;

  TankFuelList({this.fuelType, this.tanks});

  TankFuelList.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    if (json['tanks'] != null) {
      tanks = <TankFuel>[];
      json['tanks'].forEach((v) {
        tanks!.add(new TankFuel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    if (this.tanks != null) {
      data['tanks'] = this.tanks!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class TankFuel {
  String? fuelType;
  int? tankNumber;

  TankFuel({this.fuelType, this.tankNumber});

  TankFuel.fromJson(Map<String, dynamic> json) {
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