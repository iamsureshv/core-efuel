class ViewCertificateModel {
  String? status;
  String? message;
  Certificate? certificate;

  ViewCertificateModel({this.status, this.message, this.certificate});

  ViewCertificateModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    certificate = json['Certificate'] != null
        ? new Certificate.fromJson(json['Certificate'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.certificate != null) {
      data['Certificate'] = this.certificate!.toJson();
    }
    return data;
  }
}

class Certificate {
  int? id;
  String? certificateName;
  String? expireDate;
  List<String>? certificateImages;

  Certificate(
      {this.id, this.certificateName, this.expireDate, this.certificateImages});

  Certificate.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    certificateName = json['certificateName'];
    expireDate = json['expireDate'];
    certificateImages = json['certificateImages'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['certificateName'] = this.certificateName;
    data['expireDate'] = this.expireDate;
    data['certificateImages'] = this.certificateImages;
    return data;
  }
}
