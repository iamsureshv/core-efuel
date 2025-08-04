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
  double? receiptQuanitity;
  String? chamber1;
  String? chamber2;
  String? chamber3;
  String? chamber4;
  String? density15DegCelPerChalan;

  ReceiptDetails(
      {this.receiptQuanitity,
      this.chamber1,
      this.chamber2,
      this.chamber3,
      this.chamber4,
      this.density15DegCelPerChalan});

  ReceiptDetails.fromJson(Map<String, dynamic> json) {
    receiptQuanitity = json['receiptQuanitity'] ?? 0.0;
    chamber1 = json['chamber1'];
    chamber2 = json['chamber2'];
    chamber3 = json['chamber3'];
    chamber4 = json['chamber4'];
    density15DegCelPerChalan = json['density15DegCelPerChalan'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['receiptQuanitity'] = this.receiptQuanitity;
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

