
class GetCreditDetailsModel {
    String? driverFullName;
    String? vehicleNumber;
    String? createdBy;
    int? customerId;
    int? amount;
    String? creditType;
    String? fillType;
    String? fuelType;
    int? requestedLiters;

    GetCreditDetailsModel({this.driverFullName, this.vehicleNumber, this.createdBy, this.customerId, this.amount, this.creditType, this.fillType, this.fuelType, this.requestedLiters});

    GetCreditDetailsModel.fromJson(Map<String, dynamic> json) {
        driverFullName = json["driverFullName"];
        vehicleNumber = json["vehicleNumber"];
        createdBy = json["createdBy"];
        customerId = json["customerId"];
        amount = json["amount"];
        creditType = json["creditType"];
        fillType = json["fillType"];
        fuelType = json["fuelType"];
        requestedLiters = json["requestedLiters"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["driverFullName"] = driverFullName;
        _data["vehicleNumber"] = vehicleNumber;
        _data["createdBy"] = createdBy;
        _data["customerId"] = customerId;
        _data["amount"] = amount;
        _data["creditType"] = creditType;
        _data["fillType"] = fillType;
        _data["fuelType"] = fuelType;
        _data["requestedLiters"] = requestedLiters;
        return _data;
    }
}