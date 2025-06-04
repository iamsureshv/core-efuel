class ViewStockVariationModel {
  List<Data>? data;

  ViewStockVariationModel({this.data});

  ViewStockVariationModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  String? fuelType;
  List<FuelOpeningDetails>? fuelOpeningDetails;
  List<ClosingAndVariationDetails>? closingAndVariationDetails;

  Data(
      {this.fuelType,
      this.fuelOpeningDetails,
      this.closingAndVariationDetails});

  Data.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    if (json['fuelOpeningDetails'] != null) {
      fuelOpeningDetails = <FuelOpeningDetails>[];
      json['fuelOpeningDetails'].forEach((v) {
        fuelOpeningDetails!.add(new FuelOpeningDetails.fromJson(v));
      });
    }
    if (json['closingAndVariationDetails'] != null) {
      closingAndVariationDetails = <ClosingAndVariationDetails>[];
      json['closingAndVariationDetails'].forEach((v) {
        closingAndVariationDetails!
            .add(new ClosingAndVariationDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    if (this.fuelOpeningDetails != null) {
      data['fuelOpeningDetails'] =
          this.fuelOpeningDetails!.map((v) => v.toJson()).toList();
    }
    if (this.closingAndVariationDetails != null) {
      data['closingAndVariationDetails'] =
          this.closingAndVariationDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FuelOpeningDetails {
  int? tankNo;
  double? openingVolume;
  String? receipt;
  double? totalStock;

  FuelOpeningDetails(
      {this.tankNo, this.openingVolume, this.receipt, this.totalStock});

  FuelOpeningDetails.fromJson(Map<String, dynamic> json) {
    tankNo = json['tankNo'];
    openingVolume = json['openingVolume'];
    receipt = json['receipt'];
    totalStock = json['totalStock'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tankNo'] = this.tankNo;
    data['openingVolume'] = this.openingVolume;
    data['receipt'] = this.receipt;
    data['totalStock'] = this.totalStock;
    return data;
  }
}

class ClosingAndVariationDetails {
  int? tankNo;
  double? closingVolume;
  double? variation;

  ClosingAndVariationDetails({this.tankNo, this.closingVolume, this.variation});

  ClosingAndVariationDetails.fromJson(Map<String, dynamic> json) {
    tankNo = json['tankNo'];
    closingVolume = json['closingVolume'];
    variation = json['variation'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tankNo'] = this.tankNo;
    data['closingVolume'] = this.closingVolume;
    data['variation'] = this.variation;
    return data;
  }
}