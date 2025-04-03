class SuccessErrorMessageModel {
  String? message;
  String? error;
  String? creditRemarks;

  SuccessErrorMessageModel({this.message, this.error, this.creditRemarks});

  SuccessErrorMessageModel.fromJson(Map<String, dynamic> json) {
    message = json['message'] ?? "";
    error = json['error'] ?? "";
    creditRemarks = json['creditRemarks'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    data['error'] = this.error;
    data['creditRemarks'] = this.creditRemarks;

    return data;
  }
}
