class Login {
  String? token;
  int? userId;
  String? message;
  String? email;
  String? name;
  int? petrolpumpId;
  String? profilePicture;
  String? role;
  bool? isSubscribed;
  bool? isFirstTimeLogin;
  String? mobileNumber;
  int? statusCode;

  Login(
      {this.token,
      this.userId,
      this.message,
      this.email,
      this.name,
      this.petrolpumpId,
      this.profilePicture,
      this.role,
      this.isSubscribed,
      this.isFirstTimeLogin,
      this.mobileNumber,
      this.statusCode});

  Login.fromJson(Map<String, dynamic> json) {
    token = json["token"];
    userId = json["userId"];
    message = json["message"];
    email = json["email"];
    name = json["name"];
    petrolpumpId = json["petrolpumpId"];
    profilePicture = json["profilePicture"];
    role = json["role"];
    isSubscribed = json["isSubscribed"];
    isFirstTimeLogin = json["isFirstTimeLogin"];
    mobileNumber = json["mobileNumber"];
    statusCode = json["statusCode"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["token"] = token;
    _data["userId"] = userId;
    _data["message"] = message;
    _data["email"] = email;
    _data["name"] = name;
    _data["petrolpumpId"] = petrolpumpId;
    _data["profilePicture"] = profilePicture;
    _data["role"] = role;
    _data["isSubscribed"] = isSubscribed;
    _data["isFirstTimeLogin"] = isFirstTimeLogin;
    _data["mobileNumber"] = mobileNumber;
    _data["statusCode"] = statusCode;

    return _data;
  }
}
