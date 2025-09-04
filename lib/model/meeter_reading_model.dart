class MeeterReadingModel {
  String? message;
  String? status;
  List<MeterReading>? meterReading;

  MeeterReadingModel({this.message, this.status, this.meterReading});

  MeeterReadingModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    status = json['status'];
    if (json['meter_reading'] != null) {
      meterReading = <MeterReading>[];
      json['meter_reading'].forEach((v) {
        meterReading!.add(new MeterReading.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    data['status'] = this.status;
    if (this.meterReading != null) {
      data['meter_reading'] =
          this.meterReading!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class MeterReading {
  String? unitSerialNo;
  List<Nozzles>? nozzles;

  MeterReading({this.unitSerialNo, this.nozzles});

  MeterReading.fromJson(Map<String, dynamic> json) {
    unitSerialNo = json['unitSerialNo'];
    if (json['nozzles'] != null) {
      nozzles = <Nozzles>[];
      json['nozzles'].forEach((v) {
        nozzles!.add(new Nozzles.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['unitSerialNo'] = this.unitSerialNo;
    if (this.nozzles != null) {
      data['nozzles'] = this.nozzles!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Nozzles {
  int? id;
  int? nozzleNumber;
  String? fuelType;
  double? openingNozzle;
  double? closingNozzle;
  double? saleVolume;

  Nozzles(
      {this.id,
      this.nozzleNumber,
      this.fuelType,
      this.openingNozzle,
      this.closingNozzle,
      this.saleVolume});

  Nozzles.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    nozzleNumber = json['nozzleNumber'] ?? 0;
    fuelType = json['fuelType'] ?? "";
    openingNozzle = json['openingNozzle'] ?? 0.0;
    closingNozzle = json['closingNozzle'] ?? 0.0;
    saleVolume = json['saleVolume'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['nozzleNumber'] = this.nozzleNumber;
    data['fuelType'] = this.fuelType;
    data['openingNozzle'] = this.openingNozzle;
    data['closingNozzle'] = this.closingNozzle;
    data['saleVolume'] = this.saleVolume;
    return data;
  }
}

// class MeeterReadingModel {
//   String? status;
//   String? message;
//   List<MeterReading>? meterReading;

//   MeeterReadingModel({this.status, this.message, this.meterReading});

//   MeeterReadingModel.fromJson(Map<String, dynamic> json) {
//     status = json['status'];
//     message = json['message'];
//     if (json['meter reading'] != null) {
//       meterReading = <MeterReading>[];
//       json['meter reading'].forEach((v) {
//         meterReading!.add(new MeterReading.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['status'] = this.status;
//     data['message'] = this.message;
//     if (this.meterReading != null) {
//       data['meter reading'] =
//           this.meterReading!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class MeterReading {
//   String? unitSerialNo;
//   List<Nozzles>? nozzles;

//   MeterReading({this.unitSerialNo, this.nozzles});

//   MeterReading.fromJson(Map<String, dynamic> json) {
//     unitSerialNo = json['unitSerialNo'];
//     if (json['nozzles'] != null) {
//       nozzles = <Nozzles>[];
//       json['nozzles'].forEach((v) {
//         nozzles!.add(new Nozzles.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['unitSerialNo'] = this.unitSerialNo;
//     if (this.nozzles != null) {
//       data['nozzles'] = this.nozzles!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class Nozzles {
//   int? id;
//   int? nozzleNumber;
//   String? fuelType;
//   double? openingNozzle;
//   double? closingNozzle;
//   double? saleVolume;

//   Nozzles(
//       {this.id,
//       this.nozzleNumber,
//       this.fuelType,
//       this.openingNozzle,
//       this.closingNozzle,
//       this.saleVolume});

//   Nozzles.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     nozzleNumber = json['nozzleNumber'];
//     fuelType = json['fuelType'];
//     openingNozzle = json['openingNozzle'];
//     closingNozzle = json['closingNozzle'];
//     saleVolume = json['saleVolume'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['nozzleNumber'] = this.nozzleNumber;
//     data['fuelType'] = this.fuelType;
//     data['openingNozzle'] = this.openingNozzle;
//     data['closingNozzle'] = this.closingNozzle;
//     data['saleVolume'] = this.saleVolume;
//     return data;
//   }
// }
