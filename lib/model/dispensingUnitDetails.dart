
class DispensingUnitDetails {
    int? status;
    String? message;
    List<Data>? data;

    DispensingUnitDetails({this.status, this.message, this.data});

    DispensingUnitDetails.fromJson(Map<String, dynamic> json) {
        status = json["status"];
        message = json["message"];
        data = json["data"] == null ? null : (json["data"] as List).map((e) => Data.fromJson(e)).toList();
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["status"] = status;
        _data["message"] = message;
        if(data != null) {
            _data["data"] = data?.map((e) => e.toJson()).toList();
        }
        return _data;
    }
}

class Data {
    String? dispensingUnitId;
    int? nozzleNumber;
    double? closingReading;
    String? fuelTypeType;
    String? perLiterPrice;
    int? nozzleId;

    Data({this.dispensingUnitId, this.nozzleNumber, this.closingReading, this.fuelTypeType, this.perLiterPrice, this.nozzleId});

    Data.fromJson(Map<String, dynamic> json) {
        dispensingUnitId = json["dispensingUnitId"];
        nozzleNumber = json["nozzleNumber"];
        closingReading = json["closingReading"];
        fuelTypeType = json["fuelTypeType"];
        perLiterPrice = json["perLiterPrice"];
        nozzleId = json["nozzleId"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["dispensingUnitId"] = dispensingUnitId;
        _data["nozzleNumber"] = nozzleNumber;
        _data["closingReading"] = closingReading;
        _data["fuelTypeType"] = fuelTypeType;
        _data["perLiterPrice"] = perLiterPrice;
        _data["nozzleId"] = nozzleId;
        return _data;
    }
}