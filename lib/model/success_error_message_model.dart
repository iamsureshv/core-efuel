class SuccessErrorMessageModel {
  String? message;
  String? error;
  String? status;
  int? statusCode;
  String? creditRemarks;
  String? updatedImageName; 
  String? profileImage;

  SuccessErrorMessageModel({
    this.message,
    this.status,
    this.error,
    this.statusCode,
    this.creditRemarks,
    this.updatedImageName,
    this.profileImage,
  });

  SuccessErrorMessageModel.fromJson(Map<String, dynamic> json) {
    message = json['message'] ?? "";
    error = json['error'] ?? "";
    status = json['status'] ?? "";
    statusCode = json['statusCode'] ?? 0;
    creditRemarks = json['creditRemarks'] ?? "";
    updatedImageName = json['updatedImageName'] ?? "";
    profileImage = json['profileImage'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['status'] = status;
    data['statusCode'] = statusCode;
    data['error'] = error;
    data['creditRemarks'] = creditRemarks;
    data['updatedImageName'] = updatedImageName;
    data['profileImage'] = profileImage;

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
        'profileImage: $profileImage, '
        'creditRemarks: $creditRemarks'
        ')';
  }
}
