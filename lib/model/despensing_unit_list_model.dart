class DespensingUnitListModel {
  List<DispensingUnit>? dispensingUnit;
  String? message;
  String? status;

  DespensingUnitListModel({this.dispensingUnit, this.message, this.status});

  DespensingUnitListModel.fromJson(Map<String, dynamic> json) {
    if (json['dispensing-unit'] != null) {
      dispensingUnit = <DispensingUnit>[];
      json['dispensing-unit'].forEach((v) {
        dispensingUnit!.add(new DispensingUnit.fromJson(v));
      });
    }
    message = json['message'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.dispensingUnit != null) {
      data['dispensing-unit'] =
          this.dispensingUnit!.map((v) => v.toJson()).toList();
    }
    data['message'] = this.message;
    data['status'] = this.status;
    return data;
  }
}

class DispensingUnit {
  int? id;
  String? unitSerialNo;
  String? dispensingUnitImage;
  String? dispensingUnitImageName;
  List<NozzleResponses>? nozzleResponses;

  DispensingUnit(
      {this.id,
      this.unitSerialNo,
      this.dispensingUnitImage,
      this.dispensingUnitImageName,
      this.nozzleResponses});

  DispensingUnit.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    unitSerialNo = json['unitSerialNo'];
    dispensingUnitImage = json['dispensingUnitImage'] ?? "";
    dispensingUnitImageName = json['dispensingUnitImageName'] ?? "";
    if (json['nozzleResponses'] != null) {
      nozzleResponses = <NozzleResponses>[];
      json['nozzleResponses'].forEach((v) {
        nozzleResponses!.add(new NozzleResponses.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['unitSerialNo'] = this.unitSerialNo;
    data['dispensingUnitImage'] = this.dispensingUnitImage;
    data['dispensingUnitImageName'] = this.dispensingUnitImageName;
    if (this.nozzleResponses != null) {
      data['nozzleResponses'] =
          this.nozzleResponses!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class NozzleResponses {
  int? nozzleId;
  int? nozzleNumber;
  String? fuelType;
  int ? tankNumber;

  NozzleResponses({this.nozzleId, this.nozzleNumber, this.fuelType});

  NozzleResponses.fromJson(Map<String, dynamic> json) {
    nozzleId = json['nozzleId'];
    nozzleNumber = json['nozzleNumber'];
    fuelType = json['fuelType'];
    tankNumber = json['tankNumber'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['nozzleId'] = this.nozzleId;
    data['nozzleNumber'] = this.nozzleNumber;
    data['fuelType'] = this.fuelType;
    data['tankNumber'] = this.tankNumber;
    return data;
  }
}
