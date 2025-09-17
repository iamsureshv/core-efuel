
class TankDetails {
    List<TankList>? tankList;
    String? status;
    String? message;

    TankDetails({this.tankList, this.status, this.message});

    TankDetails.fromJson(Map<String, dynamic> json) {
        tankList = json["tank_list"] == null ? null : (json["tank_list"] as List).map((e) => TankList.fromJson(e)).toList();
        status = json["status"];
        message = json["message"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        if(tankList != null) {
            _data["tank_list"] = tankList?.map((e) => e.toJson()).toList();
        }
        _data["status"] = status;
        _data["message"] = message;
        return _data;
    }
}

class TankList {
    int? tankNumber;
    String? fuelType;

    TankList({this.tankNumber, this.fuelType});

    TankList.fromJson(Map<String, dynamic> json) {
        tankNumber = json["tankNumber"];
        fuelType = json["fuelType"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["tankNumber"] = tankNumber;
        _data["fuelType"] = fuelType;
        return _data;
    }
}