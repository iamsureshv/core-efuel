class CertificateListModel {
  String? status;
  List<CertificateData>? certificateData;
  String? message;

  CertificateListModel({this.status, this.certificateData, this.message});

  CertificateListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['certificate_data'] != null) {
      certificateData = <CertificateData>[];
      json['certificate_data'].forEach((v) {
        certificateData!.add(new CertificateData.fromJson(v));
      });
    }
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.certificateData != null) {
      data['certificate_data'] =
          this.certificateData!.map((v) => v.toJson()).toList();
    }
    data['message'] = this.message;
    return data;
  }
}

class CertificateData {
  int? id;
  String? certificateName;
  String? expireDate;
  List<ImageDetails>? imageDetails;

  CertificateData(
      {this.id, this.certificateName, this.expireDate, this.imageDetails});

  CertificateData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    certificateName = json['certificateName'];
    expireDate = json['expireDate'];
    if (json['imageDetails'] != null) {
      imageDetails = <ImageDetails>[];
      json['imageDetails'].forEach((v) {
        imageDetails!.add(new ImageDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['certificateName'] = this.certificateName;
    data['expireDate'] = this.expireDate;
    if (this.imageDetails != null) {
      data['imageDetails'] = this.imageDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ImageDetails {
  String? imageName;
  String? certificateImages;

  ImageDetails({this.imageName, this.certificateImages});

  ImageDetails.fromJson(Map<String, dynamic> json) {
    imageName = json['imageName'];
    certificateImages = json['certificateImages'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['imageName'] = this.imageName;
    data['certificateImages'] = this.certificateImages;
    return data;
  }
}
