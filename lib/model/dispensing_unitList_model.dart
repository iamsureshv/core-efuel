
class DispensingUnitList {
    List<String>? data;
    String? message;
    int? status;

    DispensingUnitList({this.data, this.message, this.status});

    DispensingUnitList.fromJson(Map<String, dynamic> json) {
        data = json["data"] == null ? null : List<String>.from(json["data"]);
        message = json["message"];
        status = json["status"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        if(data != null) {
            _data["data"] = data;
        }
        _data["message"] = message;
        _data["status"] = status;
        return _data;
    }
}