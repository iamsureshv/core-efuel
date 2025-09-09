class SuccessErrorMessageModel {
  String? message;
  String? error;
  String? status;
  int? statusCode;
  String? creditRemarks;

  SuccessErrorMessageModel({
    this.message,
    this.status,
    this.error,
    this.statusCode,
    this.creditRemarks,
  });

  SuccessErrorMessageModel.fromJson(Map<String, dynamic> json) {
    message = json['message'] ?? "";
    error = json['error'] ?? "";
    status = json['status'] ?? "";

    statusCode = json['statusCode'] ?? 0;
    creditRemarks = json['creditRemarks'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['status'] = status;
    data['statusCode'] = statusCode;
    data['error'] = error;
    data['creditRemarks'] = creditRemarks;
    return data;
  }

  @override
  String toString() {
    return 'SuccessErrorMessageModel('
        'message: $message, '
        'error: $error, '
        'status: $status, '
        'statusCode: $statusCode, '
        'creditRemarks: $creditRemarks'
        ')';
  }
}

// class SuccessErrorMessageModel {
//   String? message;
//   String? error;
//   int? statusCode;
//   String? creditRemarks;

//   SuccessErrorMessageModel({this.message, this.error,this.statusCode, this.creditRemarks});

//   SuccessErrorMessageModel.fromJson(Map<String, dynamic> json) {
//     message = json['message'] ?? "";
//     error = json['error'] ?? "";
//     statusCode = json['statusCode'] ?? 0;
//     creditRemarks = json['creditRemarks'] ?? "";
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['message'] = this.message;
//     data['statusCode'] = this.statusCode;
//     data['error'] = this.error;
//     data['creditRemarks'] = this.creditRemarks;

//     return data;
//   }
// }
