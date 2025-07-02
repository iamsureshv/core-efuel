class DensityRegisterDetail {
  String? status;
  String? message;
  List<Data>? data;

  DensityRegisterDetail({this.status, this.message, this.data});

  DensityRegisterDetail.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  String? fuelTypeTab;
  FuelData? fuelData;

  Data({this.fuelTypeTab, this.fuelData});

  Data.fromJson(Map<String, dynamic> json) {
    fuelTypeTab = json['fuelTypeTab'];
    fuelData = json['fuelData'] != null
        ? new FuelData.fromJson(json['fuelData'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelTypeTab'] = this.fuelTypeTab;
    if (this.fuelData != null) {
      data['fuelData'] = this.fuelData!.toJson();
    }
    return data;
  }
}

class FuelData {
  int? id;
  String? storeDate;
  String? fuelType;
  String? remark;
  String? image;
  String? base64Image;
  int? petrolPumpId;
  int? userId;
  PreDecantation? preDecantation;
  PreDecantation? postDecantation;
  ReceiptDetails? receiptDetails;
  List<TankerDetails>? tankerDetails;

  FuelData(
      {this.id,
      this.storeDate,
      this.fuelType,
      this.remark,
      this.image,
      this.base64Image,
      this.petrolPumpId,
      this.userId,
      this.preDecantation,
      this.postDecantation,
      this.receiptDetails,
      this.tankerDetails});

  FuelData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    storeDate = json['storeDate'];
    fuelType = json['fuelType'];
    remark = json['remark'];
    image = json['image'];
    base64Image = json['base64Image'];
    petrolPumpId = json['petrolPumpId'];
    userId = json['userId'];
    preDecantation = json['preDecantation'] != null
        ? new PreDecantation.fromJson(json['preDecantation'])
        : null;
    postDecantation = json['postDecantation'] != null
        ? new PreDecantation.fromJson(json['postDecantation'])
        : null;
    receiptDetails = json['receiptDetails'] != null
        ? new ReceiptDetails.fromJson(json['receiptDetails'])
        : null;
    if (json['tankerDetails'] != null) {
      tankerDetails = <TankerDetails>[];
      json['tankerDetails'].forEach((v) {
        tankerDetails!.add(new TankerDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['storeDate'] = this.storeDate;
    data['fuelType'] = this.fuelType;
    data['remark'] = this.remark;
    data['image'] = this.image;
    data['base64Image'] = this.base64Image;
    data['petrolPumpId'] = this.petrolPumpId;
    data['userId'] = this.userId;
    if (this.preDecantation != null) {
      data['preDecantation'] = this.preDecantation!.toJson();
    }
    if (this.postDecantation != null) {
      data['postDecantation'] = this.postDecantation!.toJson();
    }
    if (this.receiptDetails != null) {
      data['receiptDetails'] = this.receiptDetails!.toJson();
    }
    if (this.tankerDetails != null) {
      data['tankerDetails'] =
          this.tankerDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PreDecantation {
  String? observedDensity;
  String? observedTempreture;
  String? densityAt15DegCel;

  PreDecantation(
      {this.observedDensity, this.observedTempreture, this.densityAt15DegCel});

  PreDecantation.fromJson(Map<String, dynamic> json) {
    observedDensity = json['observedDensity'];
    observedTempreture = json['observedTempreture'];
    densityAt15DegCel = json['densityAt15DegCel'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['observedDensity'] = this.observedDensity;
    data['observedTempreture'] = this.observedTempreture;
    data['densityAt15DegCel'] = this.densityAt15DegCel;
    return data;
  }
}

class ReceiptDetails {
  double? receiptQuantity;
  String? chamber1;
  String? chamber2;
  String? chamber3;
  String? chamber4;
  String? density15DegCelPerChalan;

  ReceiptDetails(
      {this.receiptQuantity,
      this.chamber1,
      this.chamber2,
      this.chamber3,
      this.chamber4,
      this.density15DegCelPerChalan});

  ReceiptDetails.fromJson(Map<String, dynamic> json) {
    receiptQuantity = json['receiptQuantity'] ?? 0.0;
    chamber1 = json['chamber1'];
    chamber2 = json['chamber2'];
    chamber3 = json['chamber3'];
    chamber4 = json['chamber4'];
    density15DegCelPerChalan = json['density15DegCelPerChalan'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['receiptQuantity'] = this.receiptQuantity;
    data['chamber1'] = this.chamber1;
    data['chamber2'] = this.chamber2;
    data['chamber3'] = this.chamber3;
    data['chamber4'] = this.chamber4;
    data['density15DegCelPerChalan'] = this.density15DegCelPerChalan;
    return data;
  }
}

class TankerDetails {
  String? tankName;
  String? observedDensity;
  String? observedTemp;
  String? densityAt15degCel;

  TankerDetails(
      {this.tankName,
      this.observedDensity,
      this.observedTemp,
      this.densityAt15degCel});

  TankerDetails.fromJson(Map<String, dynamic> json) {
    tankName = json['tankName'];
    observedDensity = json['observedDensity'];
    observedTemp = json['observedTemp'];
    densityAt15degCel = json['densityAt15degCel'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tankName'] = this.tankName;
    data['observedDensity'] = this.observedDensity;
    data['observedTemp'] = this.observedTemp;
    data['densityAt15degCel'] = this.densityAt15degCel;
    return data;
  }
}





// class DensityRegisterDetail {
//     Data? data;
//     String? message;
//     int? status;

//     DensityRegisterDetail({this.data, this.message, this.status});

//     DensityRegisterDetail.fromJson(Map<String, dynamic> json) {
//         data = json["data"] == null ? null : Data.fromJson(json["data"]);
//         message = json["message"];
//         status = json["status"];
//     }

//     Map<String, dynamic> toJson() {
//         final Map<String, dynamic> _data = <String, dynamic>{};
//         if(data != null) {
//             _data["data"] = data?.toJson();
//         }
//         _data["message"] = message;
//         _data["status"] = status;
//         return _data;
//     }
// }

// class Data {
//     int? id;
//     String? storeDate;
//     String? fuelType;
//     String? remark;
//     dynamic image;
//     int? petrolPumpId;
//     int? userId;
//     PreDecantation? preDecantation;
//     PostDecantation? postDecantation;
//     ReceiptDetails? receiptDetails;
//     List<TankerDetails>? tankerDetails;

//     Data({this.id, this.storeDate, this.fuelType, this.remark, this.image, this.petrolPumpId, this.userId, this.preDecantation, this.postDecantation, this.receiptDetails, this.tankerDetails});

//     Data.fromJson(Map<String, dynamic> json) {
//         id = json["id"];
//         storeDate = json["storeDate"];
//         fuelType = json["fuelType"];
//         remark = json["remark"];
//         image = json["image"];
//         petrolPumpId = json["petrolPumpId"];
//         userId = json["userId"];
//         preDecantation = json["preDecantation"] == null ? null : PreDecantation.fromJson(json["preDecantation"]);
//         postDecantation = json["postDecantation"] == null ? null : PostDecantation.fromJson(json["postDecantation"]);
//         receiptDetails = json["receiptDetails"] == null ? null : ReceiptDetails.fromJson(json["receiptDetails"]);
//         tankerDetails = json["tankerDetails"] == null ? null : (json["tankerDetails"] as List).map((e) => TankerDetails.fromJson(e)).toList();
//     }

//     Map<String, dynamic> toJson() {
//         final Map<String, dynamic> _data = <String, dynamic>{};
//         _data["id"] = id;
//         _data["storeDate"] = storeDate;
//         _data["fuelType"] = fuelType;
//         _data["remark"] = remark;
//         _data["image"] = image;
//         _data["petrolPumpId"] = petrolPumpId;
//         _data["userId"] = userId;
//         if(preDecantation != null) {
//             _data["preDecantation"] = preDecantation?.toJson();
//         }
//         if(postDecantation != null) {
//             _data["postDecantation"] = postDecantation?.toJson();
//         }
//         if(receiptDetails != null) {
//             _data["receiptDetails"] = receiptDetails?.toJson();
//         }
//         if(tankerDetails != null) {
//             _data["tankerDetails"] = tankerDetails?.map((e) => e.toJson()).toList();
//         }
//         return _data;
//     }
// }

// class TankerDetails {
//     String? tankName;
//     String? observedDensity;
//     String? observedTemp;
//     String? densityAt15DegCel;

//     TankerDetails({this.tankName, this.observedDensity, this.observedTemp, this.densityAt15DegCel});

//     TankerDetails.fromJson(Map<String, dynamic> json) {
//         tankName = json["tankName"];
//         observedDensity = json["observedDensity"];
//         observedTemp = json["observedTemp"];
//         densityAt15DegCel = json["densityAt15degCel"];
//     }

//     Map<String, dynamic> toJson() {
//         final Map<String, dynamic> _data = <String, dynamic>{};
//         _data["tankName"] = tankName;
//         _data["observedDensity"] = observedDensity;
//         _data["observedTemp"] = observedTemp;
//         _data["densityAt15degCel"] = densityAt15DegCel;
//         return _data;
//     }
// }

// class ReceiptDetails {
//     String? receiptQuantity;
//     String? chamber1;
//     String? chamber2;
//     String? chamber3;
//     String? chamber4;
//     String? density15DegCelPerChalan;

//     ReceiptDetails({this.receiptQuantity, this.chamber1, this.chamber2, this.chamber3, this.chamber4, this.density15DegCelPerChalan});

//     ReceiptDetails.fromJson(Map<String, dynamic> json) {
//         receiptQuantity = json["receiptQuantity"];
//         chamber1 = json["chamber1"];
//         chamber2 = json["chamber2"];
//         chamber3 = json["chamber3"];
//         chamber4 = json["chamber4"];
//         density15DegCelPerChalan = json["density15DegCelPerChalan"];
//     }

//     Map<String, dynamic> toJson() {
//         final Map<String, dynamic> _data = <String, dynamic>{};
//         _data["receiptQuantity"] = receiptQuantity;
//         _data["chamber1"] = chamber1;
//         _data["chamber2"] = chamber2;
//         _data["chamber3"] = chamber3;
//         _data["chamber4"] = chamber4;
//         _data["density15DegCelPerChalan"] = density15DegCelPerChalan;
//         return _data;
//     }
// }

// class PostDecantation {
//     String? observedDensity;
//     String? observedTempreture;
//     String? densityAt15DegCel;

//     PostDecantation({this.observedDensity, this.observedTempreture, this.densityAt15DegCel});

//     PostDecantation.fromJson(Map<String, dynamic> json) {
//         observedDensity = json["observedDensity"];
//         observedTempreture = json["observedTempreture"];
//         densityAt15DegCel = json["densityAt15DegCel"];
//     }

//     Map<String, dynamic> toJson() {
//         final Map<String, dynamic> _data = <String, dynamic>{};
//         _data["observedDensity"] = observedDensity;
//         _data["observedTempreture"] = observedTempreture;
//         _data["densityAt15DegCel"] = densityAt15DegCel;
//         return _data;
//     }
// }

// class PreDecantation {
//     String? observedDensity;
//     String? observedTempreture;
//     String? densityAt15DegCel;

//     PreDecantation({this.observedDensity, this.observedTempreture, this.densityAt15DegCel});

//     PreDecantation.fromJson(Map<String, dynamic> json) {
//         observedDensity = json["observedDensity"];
//         observedTempreture = json["observedTempreture"];
//         densityAt15DegCel = json["densityAt15DegCel"];
//     }

//     Map<String, dynamic> toJson() {
//         final Map<String, dynamic> _data = <String, dynamic>{};
//         _data["observedDensity"] = observedDensity;
//         _data["observedTempreture"] = observedTempreture;
//         _data["densityAt15DegCel"] = densityAt15DegCel;
//         return _data;
//     }
// }