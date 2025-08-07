class GetAllAuditReportModel {
  String? status;
  String? message;
  List<String>? auditReportTypeList;

  GetAllAuditReportModel({this.status, this.message, this.auditReportTypeList});

  GetAllAuditReportModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    auditReportTypeList = json['audit_Report_type_list'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    data['audit_Report_type_list'] = this.auditReportTypeList;
    return data;
  }
}