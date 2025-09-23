class SuccessErrorMessageModel {
  String? message;
  String? error;
  String? status;
  int? statusCode;
  String? creditRemarks;
  String? updatedImageName;

  SuccessErrorMessageModel({
    this.message,
    this.status,
    this.error,
    this.statusCode,
    this.creditRemarks,
    this.updatedImageName,
  });

  SuccessErrorMessageModel.fromJson(Map<String, dynamic> json) {
    message = json['message'] ?? "";
    error = json['error'] ?? "";
    status = json['status'] ?? "";

    statusCode = json['statusCode'] ?? 0;
    creditRemarks = json['creditRemarks'] ?? "";
    updatedImageName = json['updatedImageName'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['status'] = status;
    data['statusCode'] = statusCode;
    data['error'] = error;
    data['creditRemarks'] = creditRemarks;
    data['updatedImageName'] = updatedImageName;

    return data;
  }

  @override
  String toString() {
    return 'SuccessErrorMessageModel('
        'message: $message, '
        'error: $error, '
        'status: $status, '
        'statusCode: $statusCode, '
        'updatedProfileImage: $updatedImageName, '
        'creditRemarks: $creditRemarks'
        ')';
  }
}
