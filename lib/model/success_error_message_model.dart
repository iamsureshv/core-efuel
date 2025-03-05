class SuccessErrorMessageModel {
  String? message;
  String? error;

  SuccessErrorMessageModel({this.message, this.error});

  SuccessErrorMessageModel.fromJson(Map<String, dynamic> json) {
    message = json['message'] ?? "";
    error = json['error'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    data['error'] = this.error;

    return data;
  }
}
