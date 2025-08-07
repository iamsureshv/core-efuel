class ForgotPasswordOtpGeneratorModel {
  String? status;
  ForgotPasswordOtpValidationValue? value;
  String? message;

  ForgotPasswordOtpGeneratorModel({this.status, this.value, this.message});

  ForgotPasswordOtpGeneratorModel.fromJson(Map<String, dynamic> json) {
    status = json["STATUS"];
    value = json["VALUE"] == null ? null : ForgotPasswordOtpValidationValue.fromJson(json["VALUE"]);
    message = json["MESSAGE"];
  }

  static List<ForgotPasswordOtpGeneratorModel> fromList(
      List<Map<String, dynamic>> list) {
    return list
        .map((map) => ForgotPasswordOtpGeneratorModel.fromJson(map))
        .toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["STATUS"] = status;
    if (value != null) {
      _data["VALUE"] = value?.toJson();
    }
    _data["MESSAGE"] = message;
    return _data;
  }
}

class ForgotPasswordOtpValidationValue {
  int? id;
  int? userId;
  int? otp;
  String? createdTime;
  String? expieredTime;
  User? user;

  ForgotPasswordOtpValidationValue(
      {this.id,
      this.userId,
      this.otp,
      this.createdTime,
      this.expieredTime,
      this.user});

  ForgotPasswordOtpValidationValue.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    userId = json["userId"];
    otp = json["otp"];
    createdTime = json["createdTime"];
    expieredTime = json["expieredTime"];
    user = json["user"] == null ? null : User.fromJson(json["user"]);
  }

  static List<ForgotPasswordOtpValidationValue> fromList(List<Map<String, dynamic>> list) {
    return list.map((map) => ForgotPasswordOtpValidationValue.fromJson(map)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["id"] = id;
    _data["userId"] = userId;
    _data["otp"] = otp;
    _data["createdTime"] = createdTime;
    _data["expieredTime"] = expieredTime;
    if (user != null) {
      _data["user"] = user?.toJson();
    }
    return _data;
  }
}

class User {
  int? id;
  String? emailId;
  String? mobile;
  String? password;
  String? fullName;
  int? age;
  String? identityType;
  String? identityNumber;
  String? qualification;
  String? fullAddress;
  String? state;
  String? pinCode;
  dynamic projectId;
  String? status;
  dynamic lastLogin;
  String? shiftTimeStart;
  String? shiftTimeEnd;

  User(
      {this.id,
      this.emailId,
      this.mobile,
      this.password,
      this.fullName,
      this.age,
      this.identityType,
      this.identityNumber,
      this.qualification,
      this.fullAddress,
      this.state,
      this.pinCode,
      this.projectId,
      this.status,
      this.lastLogin,
      this.shiftTimeStart,
      this.shiftTimeEnd});

  User.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    emailId = json["emailId"];
    mobile = json["mobile"];
    password = json["password"];
    fullName = json["fullName"];
    age = json["age"];
    identityType = json["identityType"];
    identityNumber = json["identityNumber"];
    qualification = json["qualification"];
    fullAddress = json["fullAddress"];
    state = json["state"];
    pinCode = json["pinCode"];
    projectId = json["projectId"];
    status = json["status"];
    lastLogin = json["lastLogin"];
    shiftTimeStart = json["shiftTimeStart"];
    shiftTimeEnd = json["shiftTimeEnd"];
  }

  static List<User> fromList(List<Map<String, dynamic>> list) {
    return list.map((map) => User.fromJson(map)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["id"] = id;
    _data["emailId"] = emailId;
    _data["mobile"] = mobile;
    _data["password"] = password;
    _data["fullName"] = fullName;
    _data["age"] = age;
    _data["identityType"] = identityType;
    _data["identityNumber"] = identityNumber;
    _data["qualification"] = qualification;
    _data["fullAddress"] = fullAddress;
    _data["state"] = state;
    _data["pinCode"] = pinCode;
    _data["projectId"] = projectId;
    _data["status"] = status;
    _data["lastLogin"] = lastLogin;
    _data["shiftTimeStart"] = shiftTimeStart;
    _data["shiftTimeEnd"] = shiftTimeEnd;
    return _data;
  }
}
