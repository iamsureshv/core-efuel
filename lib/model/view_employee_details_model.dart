class ViewEmployeeDetailsModel {
  EmployeeDocList? employeeDocList;
  String? message;
  String? status;

  ViewEmployeeDetailsModel({this.employeeDocList, this.message, this.status});

  ViewEmployeeDetailsModel.fromJson(Map<String, dynamic> json) {
    employeeDocList = json['employee_doc_list'] != null
        ? new EmployeeDocList.fromJson(json['employee_doc_list'])
        : null;
    message = json['message'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.employeeDocList != null) {
      data['employee_doc_list'] = this.employeeDocList!.toJson();
    }
    data['message'] = this.message;
    data['status'] = this.status;
    return data;
  }
}

class EmployeeDocList {
  PanResponse? panResponse;
  AadharResponse? aadharResponse;
  PoliceVerificationResponse? policeVerificationResponse;
  BankPassbookResponse? bankPassbookResponse;

  EmployeeDocList(
      {this.panResponse,
      this.aadharResponse,
      this.policeVerificationResponse,
      this.bankPassbookResponse});

  EmployeeDocList.fromJson(Map<String, dynamic> json) {
    panResponse = json['panResponse'] != null
        ? new PanResponse.fromJson(json['panResponse'])
        : null;
    aadharResponse = json['aadharResponse'] != null
        ? new AadharResponse.fromJson(json['aadharResponse'])
        : null;
    policeVerificationResponse = json['policeVerificationResponse'] != null
        ? new PoliceVerificationResponse.fromJson(
            json['policeVerificationResponse'])
        : null;
    bankPassbookResponse = json['bankPassbookResponse'] != null
        ? new BankPassbookResponse.fromJson(json['bankPassbookResponse'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.panResponse != null) {
      data['panResponse'] = this.panResponse!.toJson();
    }
    if (this.aadharResponse != null) {
      data['aadharResponse'] = this.aadharResponse!.toJson();
    }
    if (this.policeVerificationResponse != null) {
      data['policeVerificationResponse'] =
          this.policeVerificationResponse!.toJson();
    }
    if (this.bankPassbookResponse != null) {
      data['bankPassbookResponse'] = this.bankPassbookResponse!.toJson();
    }
    return data;
  }
}

class PanResponse {
  String? panNo;
  String? docName;
  String? panBase64;

  PanResponse({this.panNo, this.docName, this.panBase64});

  PanResponse.fromJson(Map<String, dynamic> json) {
    panNo = json['panNo'];
    docName = json['docName'];
    panBase64 = json['panBase64'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['panNo'] = this.panNo;
    data['docName'] = this.docName;
    data['panBase64'] = this.panBase64;
    return data;
  }
}

class AadharResponse {
  String? aadharNo;
  String? docName;
  String? aadharBase64;

  AadharResponse({this.aadharNo, this.docName, this.aadharBase64});

  AadharResponse.fromJson(Map<String, dynamic> json) {
    aadharNo = json['aadharNo'];
    docName = json['docName'];
    aadharBase64 = json['aadharBase64'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['aadharNo'] = this.aadharNo;
    data['docName'] = this.docName;
    data['aadharBase64'] = this.aadharBase64;
    return data;
  }
}

class PoliceVerificationResponse {
  String? docName;
  String? policeVerificationDoc;

  PoliceVerificationResponse({this.docName, this.policeVerificationDoc});

  PoliceVerificationResponse.fromJson(Map<String, dynamic> json) {
    docName = json['docName'];
    policeVerificationDoc = json['policeVerificationDoc'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['docName'] = this.docName;
    data['policeVerificationDoc'] = this.policeVerificationDoc;
    return data;
  }
}

class BankPassbookResponse {
  String? docName;
  String? bankBase64;

  BankPassbookResponse({this.docName, this.bankBase64});

  BankPassbookResponse.fromJson(Map<String, dynamic> json) {
    docName = json['docName'];
    bankBase64 = json['bankBase64'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['docName'] = this.docName;
    data['bankBase64'] = this.bankBase64;
    return data;
  }
}