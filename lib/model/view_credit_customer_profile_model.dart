class ViewCreditCustomerProfileModel {
  String? status;
  String? message;
  ProfileData? profileData;

  ViewCreditCustomerProfileModel({this.status, this.message, this.profileData});

  ViewCreditCustomerProfileModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    profileData = json['profile_data'] != null
        ? new ProfileData.fromJson(json['profile_data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.profileData != null) {
      data['profile_data'] = this.profileData!.toJson();
    }
    return data;
  }
}

class ProfileData {
  int? customerId;
  String? name;
  double? currentBalance;
  double? creditLimit;
  String? endDate;
  String? phoneNumber;
  String? address;
  double? dueAmount;
  String? companyName;
  String? identityProof;
  String? identityProofBase64;
  String? bankCheque;
  String? bankChequeBase64;
  List<Vehicle>? vehicle;
  CreditTerms? creditTerms;

  ProfileData(
      {this.customerId,
      this.name,
      this.currentBalance,
      this.creditLimit,
      this.endDate,
      this.phoneNumber,
      this.address,
      this.dueAmount,
      this.companyName,
      this.identityProof,
      this.identityProofBase64,
      this.bankCheque,
      this.bankChequeBase64,
      this.vehicle,
      this.creditTerms});

  ProfileData.fromJson(Map<String, dynamic> json) {
    customerId = json['customerId'];
    name = json['name'];
    currentBalance = json['currentBalance'];
    creditLimit = json['creditLimit'];
    endDate = json['endDate'];
    phoneNumber = json['phoneNumber'];
    address = json['address'];
    dueAmount = json['dueAmount'];
    companyName = json['companyName'];
    identityProof = json['identityProof'];
    identityProofBase64 = json['identityProofBase64'];
    bankCheque = json['bankCheque'];
    bankChequeBase64 = json['bankChequeBase64'];
    if (json['vehicle'] != null) {
      vehicle = <Vehicle>[];
      json['vehicle'].forEach((v) {
        vehicle!.add(new Vehicle.fromJson(v));
      });
    }
    creditTerms = json['creditTerms'] != null
        ? new CreditTerms.fromJson(json['creditTerms'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['customerId'] = this.customerId;
    data['name'] = this.name;
    data['currentBalance'] = this.currentBalance;
    data['creditLimit'] = this.creditLimit;
    data['endDate'] = this.endDate;
    data['phoneNumber'] = this.phoneNumber;
    data['address'] = this.address;
    data['dueAmount'] = this.dueAmount;
    data['companyName'] = this.companyName;
    data['identityProof'] = this.identityProof;
    data['identityProofBase64'] = this.identityProofBase64;
    data['bankCheque'] = this.bankCheque;
    data['bankChequeBase64'] = this.bankChequeBase64;
    if (this.vehicle != null) {
      data['vehicle'] = this.vehicle!.map((v) => v.toJson()).toList();
    }
    if (this.creditTerms != null) {
      data['creditTerms'] = this.creditTerms!.toJson();
    }
    return data;
  }
}

class Vehicle {
  int? vehicleId;
  String? vehicleType;
  String? vehicleNumber;
  String? fuelType;
  double? tankCapacity;

  Vehicle(
      {this.vehicleId,
      this.vehicleType,
      this.vehicleNumber,
      this.fuelType,
      this.tankCapacity});

  Vehicle.fromJson(Map<String, dynamic> json) {
    vehicleId = json['vehicleId'];
    vehicleType = json['vehicleType'];
    vehicleNumber = json['vehicleNumber'];
    fuelType = json['fuelType'];
    tankCapacity = json['tankCapacity'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['vehicleId'] = this.vehicleId;
    data['vehicleType'] = this.vehicleType;
    data['vehicleNumber'] = this.vehicleNumber;
    data['fuelType'] = this.fuelType;
    data['tankCapacity'] = this.tankCapacity;
    return data;
  }
}

class CreditTerms {
  String? startDate;
  String? endDate;
  String? repaymentTerms;
  double? interestRate;

  CreditTerms(
      {this.startDate, this.endDate, this.repaymentTerms, this.interestRate});

  CreditTerms.fromJson(Map<String, dynamic> json) {
    startDate = json['startDate'];
    endDate = json['endDate'];
    repaymentTerms = json['repaymentTerms'];
    interestRate = json['interestRate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['startDate'] = this.startDate;
    data['endDate'] = this.endDate;
    data['repaymentTerms'] = this.repaymentTerms;
    data['interestRate'] = this.interestRate;
    return data;
  }
}
