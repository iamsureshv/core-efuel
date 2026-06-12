// class DespensingUnitListModel {
//   List<DispensingUnit>? dispensingUnit;
//   String? message;
//   String? status;

//   DespensingUnitListModel({this.dispensingUnit, this.message, this.status});

//   DespensingUnitListModel.fromJson(Map<String, dynamic> json) {
//     if (json['dispensing-unit'] != null) {
//       dispensingUnit = <DispensingUnit>[];
//       json['dispensing-unit'].forEach((v) {
//         dispensingUnit!.add(new DispensingUnit.fromJson(v));
//       });
//     }
//     message = json['message'];
//     status = json['status'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     if (this.dispensingUnit != null) {
//       data['dispensing-unit'] =
//           this.dispensingUnit!.map((v) => v.toJson()).toList();
//     }
//     data['message'] = this.message;
//     data['status'] = this.status;
//     return data;
//   }
// }

// class DispensingUnit {
//   int? id;
//   String? unitSerialNo;
//   String? dispensingUnitImage;
//   String? dispensingUnitImageName;
//   List<NozzleResponses>? nozzleResponses;

//   DispensingUnit(
//       {this.id,
//       this.unitSerialNo,
//       this.dispensingUnitImage,
//       this.dispensingUnitImageName,
//       this.nozzleResponses});

//   DispensingUnit.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     unitSerialNo = json['unitSerialNo'];
//     dispensingUnitImage = json['dispensingUnitImage'] ?? "";
//     dispensingUnitImageName = json['dispensingUnitImageName'] ?? "";
//     if (json['nozzleResponses'] != null) {
//       nozzleResponses = <NozzleResponses>[];
//       json['nozzleResponses'].forEach((v) {
//         nozzleResponses!.add(new NozzleResponses.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['unitSerialNo'] = this.unitSerialNo;
//     data['dispensingUnitImage'] = this.dispensingUnitImage;
//     data['dispensingUnitImageName'] = this.dispensingUnitImageName;
//     if (this.nozzleResponses != null) {
//       data['nozzleResponses'] =
//           this.nozzleResponses!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// // class NozzleResponses {
// //   int? nozzleId;
// //   int? nozzleNumber;
// //   String? fuelType;
// //   int ? tankNumber;

// //   NozzleResponses({this.nozzleId, this.nozzleNumber, this.fuelType});

// //   NozzleResponses.fromJson(Map<String, dynamic> json) {
// //     nozzleId = json['nozzleId'];
// //     nozzleNumber = json['nozzleNumber'];
// //     fuelType = json['fuelType'];
// //     tankNumber = json['tankNumber'];
// //   }

// //   Map<String, dynamic> toJson() {
// //     final Map<String, dynamic> data = new Map<String, dynamic>();
// //     data['nozzleId'] = this.nozzleId;
// //     data['nozzleNumber'] = this.nozzleNumber;
// //     data['fuelType'] = this.fuelType;
// //     data['tankNumber'] = this.tankNumber;
// //     return data;
// //   }
// // }


// class NozzleResponses {
//   int? nozzleId;
//   int? nozzleNumber;
//   String? fuelType;
//   int? tankNumber;
//   String? closingNozzleReading; // ADD THIS

//   NozzleResponses({
//     this.nozzleId,
//     this.nozzleNumber,
//     this.fuelType,
//     this.tankNumber,
//     this.closingNozzleReading, // ADD THIS
//   });

//   NozzleResponses.fromJson(Map<String, dynamic> json) {
//     nozzleId = json['nozzleId'];
//     nozzleNumber = json['nozzleNumber'];
//     fuelType = json['fuelType'];
//     tankNumber = json['tankNumber'];
//     closingNozzleReading = json['closingNozzleReading']; // ADD THIS
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['nozzleId'] = this.nozzleId;
//     data['nozzleNumber'] = this.nozzleNumber;
//     data['fuelType'] = this.fuelType;
//     data['tankNumber'] = this.tankNumber;
//     data['closingNozzleReading'] = this.closingNozzleReading; // ADD THIS
//     return data;
//   }
// }



class DespensingUnitListModel {
    String? status;
    String? message;
    List<DispensingUnit>? dispensingUnit;

    DespensingUnitListModel({this.status, this.message, this.dispensingUnit});

    DespensingUnitListModel.fromJson(Map<String, dynamic> json) {
        status = json["status"];
        message = json["message"];
        dispensingUnit = json["dispensing-unit"] == null ? null : (json["dispensing-unit"] as List).map((e) => DispensingUnit.fromJson(e)).toList();
    }

    static List<DespensingUnitListModel> fromList(List<Map<String, dynamic>> list) {
        return list.map(DespensingUnitListModel.fromJson).toList();
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["status"] = status;
        _data["message"] = message;
        if(dispensingUnit != null) {
            _data["dispensing-unit"] = dispensingUnit?.map((e) => e.toJson()).toList();
        }
        return _data;
    }
}

class DispensingUnit {
    int? id;
    String? unitSerialNo;
    dynamic dispensingUnitImage;
    String? dispensingUnitImageName;
    List<NozzleResponses>? nozzleResponses;

    DispensingUnit({this.id, this.unitSerialNo, this.dispensingUnitImage, this.dispensingUnitImageName, this.nozzleResponses});

    DispensingUnit.fromJson(Map<String, dynamic> json) {
        id = (json["id"] as num).toInt();
        unitSerialNo = json["unitSerialNo"];
        dispensingUnitImage = json["dispensingUnitImage"];
        dispensingUnitImageName = json["dispensingUnitImageName"];
        nozzleResponses = json["nozzleResponses"] == null ? null : (json["nozzleResponses"] as List).map((e) => NozzleResponses.fromJson(e)).toList();
    }

    static List<DispensingUnit> fromList(List<Map<String, dynamic>> list) {
        return list.map(DispensingUnit.fromJson).toList();
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["id"] = id;
        _data["unitSerialNo"] = unitSerialNo;
        _data["dispensingUnitImage"] = dispensingUnitImage;
        _data["dispensingUnitImageName"] = dispensingUnitImageName;
        if(nozzleResponses != null) {
            _data["nozzleResponses"] = nozzleResponses?.map((e) => e.toJson()).toList();
        }
        return _data;
    }
}

class NozzleResponses {
    int? nozzleId;
    int? nozzleNumber;
    String? fuelType;
    int? tankNumber;
    double? closingReading;
    int? nozzleReadingId;

    NozzleResponses({this.nozzleId, this.nozzleNumber, this.fuelType, this.tankNumber, this.closingReading, this.nozzleReadingId});

    NozzleResponses.fromJson(Map<String, dynamic> json) {
        nozzleId = (json["nozzleId"] as num).toInt();
        nozzleNumber = (json["nozzleNumber"] as num).toInt();
        fuelType = json["fuelType"];
        tankNumber = (json["tankNumber"] as num).toInt();
        closingReading = (json["closingReading"] as num).toDouble();
        nozzleReadingId = (json["nozzleReadingId"] as num).toInt();
    }

    static List<NozzleResponses> fromList(List<Map<String, dynamic>> list) {
        return list.map(NozzleResponses.fromJson).toList();
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["nozzleId"] = nozzleId;
        _data["nozzleNumber"] = nozzleNumber;
        _data["fuelType"] = fuelType;
        _data["tankNumber"] = tankNumber;
        _data["closingReading"] = closingReading;
        _data["nozzleReadingId"] = nozzleReadingId;
        return _data;
    }
}