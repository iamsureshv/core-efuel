class Login {
  final String? token;
  final int? userId;
  final String? message;
  final String? email;
  final String? name;
  final int? petrolpumpId;
  final String? profilePicture;
  final String? subscriptionEndDate;
  final String? role;
  final String? petrolpumpName;
  final int? roleId;
  final bool? isSubscribed;
  final bool? isFirstTimeLogin;
  final bool? isInitialSetupComplete;
  final String? mobileNumber;
  final String? alreadyLoggedInDeviceId;
  final bool? anotherDeviceLoggedIn;

  Login({
    this.token,
    this.userId,
    this.message,
    this.email,
    this.name,
    this.petrolpumpId,
    this.profilePicture,
    this.subscriptionEndDate,
    this.petrolpumpName,
    this.role,
    this.roleId,
    this.isSubscribed,
    this.isFirstTimeLogin,
    this.isInitialSetupComplete,
    this.mobileNumber,
    this.alreadyLoggedInDeviceId,
    this.anotherDeviceLoggedIn,
  });

  factory Login.fromJson(Map<String, dynamic> json) {
    return Login(
      token: json["token"],
      userId: json["userId"],
      message: json["message"],
      email: json["email"],
      name: json["name"],
      roleId: json["roleId"],
      petrolpumpId: json["petrolpumpId"],
      profilePicture: json["profilePicture"],
      petrolpumpName: json["petrolpumpName"],
      subscriptionEndDate: json["subscriptionEndDate"],
      role: json["role"],
      isSubscribed: json["isSubscribed"] ?? false,
      isFirstTimeLogin: json["isFirstTimeLogin"] ?? false,
      isInitialSetupComplete: json["isInitialSetupComplete"] ?? false,
      mobileNumber: json["mobileNumber"],
      alreadyLoggedInDeviceId: json["alreadyLoggedInDeviceId"] ?? "",
      anotherDeviceLoggedIn: json["anotherDeviceLoggedIn"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "token": token,
      "userId": userId,
      "message": message,
      "email": email,
      "name": name,
      "roleId": roleId,
      "petrolpumpId": petrolpumpId,
      "profilePicture": profilePicture,
      "petrolpumpName":petrolpumpName,
      "subscriptionEndDate": subscriptionEndDate,
      "role": role,
      "isSubscribed": isSubscribed,
      "isFirstTimeLogin": isFirstTimeLogin,
      "isInitialSetupComplete": isInitialSetupComplete,
      "mobileNumber": mobileNumber,
      "alreadyLoggedInDeviceId": alreadyLoggedInDeviceId,
      "anotherDeviceLoggedIn": anotherDeviceLoggedIn,
    };
  }
}
