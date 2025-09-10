class EmployeeListModel {
  String? message;
  String? status;
  List<EmployeeList>? employeeList;

  EmployeeListModel({this.message, this.status, this.employeeList});

  EmployeeListModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    status = json['status'];
    if (json['employee_list'] != null) {
      employeeList = <EmployeeList>[];
      json['employee_list'].forEach((v) {
        employeeList!.add(new EmployeeList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    data['status'] = this.status;
    if (this.employeeList != null) {
      data['employee_list'] =
          this.employeeList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class EmployeeList {
  int? id;
  String? fullName;
  String? profilePicture;
  String? emailId;
  String? designation;
  String? primaryContact;
  String? secondaryContact;
  String? bloodGroup;
  String? dateOfJoining;
  String? base64Image;
  String? shiftStatus;

  EmployeeList(
      {this.id,
      this.fullName,
      this.profilePicture,
      this.designation,
      this.emailId,
      this.primaryContact,
      this.secondaryContact,
      this.bloodGroup,
      this.dateOfJoining,
      this.base64Image,
      this.shiftStatus});

  EmployeeList.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    fullName = json['fullName'] ?? "-";
    profilePicture = json['profilePicture'] ?? "-";
    emailId = json['emailId'] ?? "-";
    designation = json['designation'] ?? "-";
    primaryContact = json['primaryContact'] ?? "-";
    secondaryContact = json['secondaryContact'] ?? "-";
    bloodGroup = json['bloodGroup'] ?? "-";
    dateOfJoining = json['dateOfJoining'] ?? "-";
    base64Image = json['base64Image'] ?? "-";
    shiftStatus = json['shiftStatus'] ?? "-";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fullName'] = this.fullName;
    data['profilePicture'] = this.profilePicture;
    data['emailId'] = this.emailId;
    data['designation'] = this.designation;
    data['primaryContact'] = this.primaryContact;
    data['secondaryContact'] = this.secondaryContact;
    data['bloodGroup'] = this.bloodGroup;
    data['dateOfJoining'] = this.dateOfJoining;
    data['base64Image'] = this.base64Image;
    data['shiftStatus'] = this.shiftStatus;
    return data;
  }
}
