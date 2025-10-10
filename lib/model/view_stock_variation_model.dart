class ViewStockVariationModel {
  List<Data>? data;

  ViewStockVariationModel({this.data});

  ViewStockVariationModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null && json['data'] is List) {
      data = (json['data'] as List)
          .map((v) => Data.fromJson(v as Map<String, dynamic>))
          .toList();
    } else {
      data = [];
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data?.map((v) => v.toJson()).toList(),
    };
  }
}

class Data {
  String? fuelType;
  List<FuelOpeningDetails>? fuelOpeningDetails;
  List<ClosingAndVariationDetails>? closingAndVariationDetails;

  Data({
    this.fuelType,
    this.fuelOpeningDetails,
    this.closingAndVariationDetails,
  });

  Data.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    fuelOpeningDetails = (json['fuelOpeningDetails'] as List<dynamic>?)
        ?.map((e) => FuelOpeningDetails.fromJson(e))
        .toList();
    closingAndVariationDetails =
        (json['closingAndVariationDetails'] as List<dynamic>?)
            ?.map((e) => ClosingAndVariationDetails.fromJson(e))
            .toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'fuelType': fuelType,
      'fuelOpeningDetails': fuelOpeningDetails?.map((e) => e.toJson()).toList(),
      'closingAndVariationDetails':
          closingAndVariationDetails?.map((e) => e.toJson()).toList(),
    };
  }
}

class FuelOpeningDetails {
  int? tankNo;
  double? openingVolume;
  double? receipt;
  double? totalStock;

  FuelOpeningDetails({
    this.tankNo,
    this.openingVolume,
    this.receipt,
    this.totalStock,
  });

  FuelOpeningDetails.fromJson(Map<String, dynamic> json) {
    tankNo = json['tankNo'] ?? 0;
    openingVolume = (json['openingVolume'] ?? 0).toDouble();
    receipt = (json['receipt'] ?? 0).toDouble();
    totalStock = (json['totalStock'] ?? 0).toDouble();
  }

  Map<String, dynamic> toJson() {
    return {
      'tankNo': tankNo,
      'openingVolume': openingVolume,
      'receipt': receipt,
      'totalStock': totalStock,
    };
  }
}

class ClosingAndVariationDetails {
  int? tankNo;
  double? closingVolume;
  double? variation;

  ClosingAndVariationDetails({
    this.tankNo,
    this.closingVolume,
    this.variation,
  });

  ClosingAndVariationDetails.fromJson(Map<String, dynamic> json) {
    tankNo = json['tankNo'] ?? 0;
    closingVolume = (json['closingVolume'] ?? 0).toDouble();
    variation = (json['variation'] ?? 0).toDouble();
  }

  Map<String, dynamic> toJson() {
    return {
      'tankNo': tankNo,
      'closingVolume': closingVolume,
      'variation': variation,
    };
  }
}
