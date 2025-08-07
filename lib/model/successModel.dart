
class SuccessModel {
    String? status;
    String? message;

    SuccessModel({this.status, this.message});

    SuccessModel.fromJson(Map<String, dynamic> json) {
        status = json["status"];
        message = json["message"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["status"] = status;
        _data["message"] = message;
        return _data;
    }
}