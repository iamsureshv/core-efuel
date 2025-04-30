class CretificateListModel {
  String? status;
  String? message;
  List<CertificateData>? certificateData;

  CretificateListModel({this.status, this.message, this.certificateData});

  CretificateListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['certificate_data'] != null) {
      certificateData = <CertificateData>[];
      json['certificate_data'].forEach((v) {
        certificateData!.add(new CertificateData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.certificateData != null) {
      data['certificate_data'] =
          this.certificateData!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CertificateData {
  int? id;
  String? certificateName;
  String? expireDate;
  List<String>? certificateImages;

  CertificateData(
      {this.id, this.certificateName, this.expireDate, this.certificateImages});

  CertificateData.fromJson(Map<String, dynamic> json) {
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