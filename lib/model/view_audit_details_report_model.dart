class GetAuditDetailsModel {
  String? status;
  String? message;
  AuditData? auditData;

  GetAuditDetailsModel({this.status, this.message, this.auditData});

  GetAuditDetailsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    auditData = json['audit_data'] != null
        ? new AuditData.fromJson(json['audit_data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.auditData != null) {
      data['audit_data'] = this.auditData!.toJson();
    }
    return data;
  }
}

class AuditData {
  int? id;
  String? date;
  String? auditDocName;
  String? auditRemark;
  String? base64Image;

  AuditData(
      {this.id,
      this.date,
      this.auditDocName,
      this.auditRemark,
      this.base64Image});

  AuditData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    date = json['date'];
    auditDocName = json['auditDocName'];
    auditRemark = json['auditRemark'];
    base64Image = json['base64Image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['date'] = this.date;
    data['auditDocName'] = this.auditDocName;
    data['auditRemark'] = this.auditRemark;
    data['base64Image'] = this.base64Image;
    return data;
  }
}
