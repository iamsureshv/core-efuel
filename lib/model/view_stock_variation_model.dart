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
    closingAndVariationDetails = (json['closingAndVariationDetails'] as List<dynamic>?)
        ?.map((e) => ClosingAndVariationDetails.fromJson(e))
        .toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'fuelType': fuelType,
      'fuelOpeningDetails': fuelOpeningDetails?.map((e) => e.toJson()).toList(),
      'closingAndVariationDetails': closingAndVariationDetails?.map((e) => e.toJson()).toList(),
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



// class ViewStockVariationModel {
//   List<Data>? data;

//   ViewStockVariationModel({this.data});

//   ViewStockVariationModel.fromJson(Map<String, dynamic> json) {
//     if (json['data'] != null) {
//       data = <Data>[];
//       json['data'].forEach((v) {
//         data!.add(new Data.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     if (this.data != null) {
//       data['data'] = this.data!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class Data {
//   String? fuelType;
//   List<FuelOpeningDetails>? fuelOpeningDetails;
//   List<ClosingAndVariationDetails>? closingAndVariationDetails;

//   Data(
//       {this.fuelType,
//       this.fuelOpeningDetails,
//       this.closingAndVariationDetails});

//   Data.fromJson(Map<String, dynamic> json) {
//     fuelType = json['fuelType'];
//     if (json['fuelOpeningDetails'] != null) {
//       // fuelOpeningDetails = <FuelOpeningDetails>[];
//       // json['fuelOpeningDetails'].forEach((v) {
//       //   fuelOpeningDetails!.add(new FuelOpeningDetails.fromJson(v));
//       // });
//       fuelOpeningDetails = (json['fuelOpeningDetails'] as List<dynamic>?)
//               ?.map((v) => FuelOpeningDetails.fromJson(v))
//               .toList() ??
//           [];
//     }
//     if (json['closingAndVariationDetails'] != null) {
//       closingAndVariationDetails = <ClosingAndVariationDetails>[];
//       json['closingAndVariationDetails'].forEach((v) {
//         closingAndVariationDetails!
//             .add(new ClosingAndVariationDetails.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['fuelType'] = this.fuelType;
//     if (this.fuelOpeningDetails != null) {
//       data['fuelOpeningDetails'] =
//           this.fuelOpeningDetails!.map((v) => v.toJson()).toList();
//     }
//     if (this.closingAndVariationDetails != null) {
//       data['closingAndVariationDetails'] =
//           this.closingAndVariationDetails!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class FuelOpeningDetails {
//   int? tankNo;
//   double? openingVolume;
//   double? receipt;
//   double? totalStock;

//   FuelOpeningDetails(
//       {this.tankNo, this.openingVolume, this.receipt, this.totalStock});

//   FuelOpeningDetails.fromJson(Map<String, dynamic> json) {
//     tankNo = json['tankNo'] ?? 0;
//     openingVolume = json['openingVolume'] ?? 0.0;
//     receipt = json['receipt'] ?? 0.0;
//     totalStock = json['totalStock'] ?? 0.0;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['tankNo'] = this.tankNo;
//     data['openingVolume'] = this.openingVolume;
//     data['receipt'] = this.receipt;
//     data['totalStock'] = this.totalStock;
//     return data;
//   }
// }

// class ClosingAndVariationDetails {
//   int? tankNo;
//   double? closingVolume;
//   double? variation;

//   ClosingAndVariationDetails({this.tankNo, this.closingVolume, this.variation});

//   ClosingAndVariationDetails.fromJson(Map<String, dynamic> json) {
//     tankNo = json['tankNo'];
//     closingVolume = json['closingVolume'];
//     variation = json['variation'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['tankNo'] = this.tankNo;
//     data['closingVolume'] = this.closingVolume;
//     data['variation'] = this.variation;
//     return data;
//   }
// }
