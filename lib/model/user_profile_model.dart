class UserProfileModel {
  String? message;
  String? status;
  UserProfileResponse? userProfileResponse;

  UserProfileModel({this.message, this.status, this.userProfileResponse});

  UserProfileModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    status = json['status'];
    userProfileResponse = json['user_profile_response'] != null
        ? new UserProfileResponse.fromJson(json['user_profile_response'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    data['status'] = this.status;
    if (this.userProfileResponse != null) {
      data['user_profile_response'] = this.userProfileResponse!.toJson();
    }
    return data;
  }
}

class UserProfileResponse {
  ProfileResponse? profileResponse;
  PetrolPumpResponse? petrolPumpResponse;
  SubscriptionResponse? subscriptionResponse;

  UserProfileResponse(
      {this.profileResponse,
      this.petrolPumpResponse,
      this.subscriptionResponse});

  UserProfileResponse.fromJson(Map<String, dynamic> json) {
    profileResponse = json['profileResponse'] != null
        ? new ProfileResponse.fromJson(json['profileResponse'])
        : null;
    petrolPumpResponse = json['petrolPumpResponse'] != null
        ? new PetrolPumpResponse.fromJson(json['petrolPumpResponse'])
        : null;
    subscriptionResponse = json['subscriptionResponse'] != null
        ? new SubscriptionResponse.fromJson(json['subscriptionResponse'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.profileResponse != null) {
      data['profileResponse'] = this.profileResponse!.toJson();
    }
    if (this.petrolPumpResponse != null) {
      data['petrolPumpResponse'] = this.petrolPumpResponse!.toJson();
    }
    if (this.subscriptionResponse != null) {
      data['subscriptionResponse'] = this.subscriptionResponse!.toJson();
    }
    return data;
  }
}

class ProfileResponse {
  int? userId;
  String? fullName;
  String? mobileNo;
  String? companyEmail;
  String? role;
  String? base64Image;
  String? notificationType;

  ProfileResponse(
      {this.userId,
      this.fullName,
      this.mobileNo,
      this.companyEmail,
      this.role,
      this.base64Image,
      this.notificationType});

  ProfileResponse.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
    fullName = json['fullName'];
    mobileNo = json['mobileNo'];
    companyEmail = json['companyEmail'];
    role = json['role'];
    base64Image = json['base64Image'];
    notificationType = json['notificationType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userId'] = this.userId;
    data['fullName'] = this.fullName;
    data['mobileNo'] = this.mobileNo;
    data['companyEmail'] = this.companyEmail;
    data['role'] = this.role;
    data['base64Image'] = this.base64Image;
    data['notificationType'] = this.notificationType;
    return data;
  }
}

class PetrolPumpResponse {
  String? petrolPumpName;
  String? petrolPumpAddress;

  PetrolPumpResponse({this.petrolPumpName, this.petrolPumpAddress});

  PetrolPumpResponse.fromJson(Map<String, dynamic> json) {
    petrolPumpName = json['petrolPumpName'];
    petrolPumpAddress = json['petrolPumpAddress'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['petrolPumpName'] = this.petrolPumpName;
    data['petrolPumpAddress'] = this.petrolPumpAddress;
    return data;
  }
}

class SubscriptionResponse {
  String? subscriptionType;
  String? subscriptionStartDate;
  String? subscriptionEndDate;
  String? status;

  SubscriptionResponse(
      {this.subscriptionType,
      this.subscriptionStartDate,
      this.subscriptionEndDate,
      this.status});

  SubscriptionResponse.fromJson(Map<String, dynamic> json) {
    subscriptionType = json['subscriptionType'];
    subscriptionStartDate = json['subscriptionStartDate'];
    subscriptionEndDate = json['subscriptionEndDate'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['subscriptionType'] = this.subscriptionType;
    data['subscriptionStartDate'] = this.subscriptionStartDate;
    data['subscriptionEndDate'] = this.subscriptionEndDate;
    data['status'] = this.status;
    return data;
  }
}



// class UserProfileModel {
//   String? message;
//   String? status;
//   UserProfileResponse? userProfileResponse;

//   UserProfileModel({this.message, this.status, this.userProfileResponse});

//   UserProfileModel.fromJson(Map<String, dynamic> json) {
//     message = json['message'];
//     status = json['status'];
//     userProfileResponse = json['user_profile_response'] != null
//         ? new UserProfileResponse.fromJson(json['user_profile_response'])
//         : null;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['message'] = this.message;
//     data['status'] = this.status;
//     if (this.userProfileResponse != null) {
//       data['user_profile_response'] = this.userProfileResponse!.toJson();
//     }
//     return data;
//   }
// }

// class UserProfileResponse {
//   ProfileResponse? profileResponse;
//   PetrolPumpResponse? petrolPumpResponse;

//   UserProfileResponse({this.profileResponse, this.petrolPumpResponse});

//   UserProfileResponse.fromJson(Map<String, dynamic> json) {
//     profileResponse = json['profileResponse'] != null
//         ? new ProfileResponse.fromJson(json['profileResponse'])
//         : null;
//     petrolPumpResponse = json['petrolPumpResponse'] != null
//         ? new PetrolPumpResponse.fromJson(json['petrolPumpResponse'])
//         : null;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     if (this.profileResponse != null) {
//       data['profileResponse'] = this.profileResponse!.toJson();
//     }
//     if (this.petrolPumpResponse != null) {
//       data['petrolPumpResponse'] = this.petrolPumpResponse!.toJson();
//     }
//     return data;
//   }
// }

// class ProfileResponse {
//   int? userId;
//   String? fullName;
//   String? mobileNo;
//   String? companyEmail;
//   String? role;
//   String? base64Image;

//   ProfileResponse(
//       {this.userId,
//       this.fullName,
//       this.mobileNo,
//       this.companyEmail,
//       this.role,
//       this.base64Image});

//   ProfileResponse.fromJson(Map<String, dynamic> json) {
//     userId = json['userId'];
//     fullName = json['fullName'];
//     mobileNo = json['mobileNo'];
//     companyEmail = json['companyEmail'];
//     role = json['role'];
//     base64Image = json['base64Image'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['userId'] = this.userId;
//     data['fullName'] = this.fullName;
//     data['mobileNo'] = this.mobileNo;
//     data['companyEmail'] = this.companyEmail;
//     data['role'] = this.role;
//     data['base64Image'] = this.base64Image;
//     return data;
//   }
// }

// class PetrolPumpResponse {
//   String? petrolPumpName;
//   String? petrolPumpAddress;

//   PetrolPumpResponse({this.petrolPumpName, this.petrolPumpAddress});

//   PetrolPumpResponse.fromJson(Map<String, dynamic> json) {
//     petrolPumpName = json['petrolPumpName'];
//     petrolPumpAddress = json['petrolPumpAddress'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['petrolPumpName'] = this.petrolPumpName;
//     data['petrolPumpAddress'] = this.petrolPumpAddress;
//     return data;
//   }
// }
