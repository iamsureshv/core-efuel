class CreateDensityRegisterModel {
  DensityDetailsRequest? densityDetailsRequest;
  List<TankerDetailsRequests>? tankerDetailsRequests;
  ReciptDetailsReq? reciptDetailsReq;
  PredecantationdensityReq? predecantationdensityReq;
  PredecantationdensityReq? postDecantationDensityReq;

  CreateDensityRegisterModel({
    this.densityDetailsRequest,
    this.tankerDetailsRequests,
    this.reciptDetailsReq,
    this.predecantationdensityReq,
    this.postDecantationDensityReq,
  });

  CreateDensityRegisterModel.fromJson(Map<String, dynamic> json) {
    densityDetailsRequest = json['densityDetailsRequest'] != null
        ? DensityDetailsRequest.fromJson(json['densityDetailsRequest'])
        : null;
    if (json['tankerDetailsRequests'] != null) {
      tankerDetailsRequests = <TankerDetailsRequests>[];
      json['tankerDetailsRequests'].forEach((v) {
        tankerDetailsRequests!.add(TankerDetailsRequests.fromJson(v));
      });
    }
    reciptDetailsReq = json['reciptDetailsReq'] != null
        ? ReciptDetailsReq.fromJson(json['reciptDetailsReq'])
        : null;
    predecantationdensityReq = json['predecantationdensityReq'] != null
        ? PredecantationdensityReq.fromJson(json['predecantationdensityReq'])
        : null;
    postDecantationDensityReq = json['postDecantationDensityReq'] != null
        ? PredecantationdensityReq.fromJson(json['postDecantationDensityReq'])
        : null;
  }

  CreateDensityRegisterModel copyWith({
    DensityDetailsRequest? densityDetailsRequest,
    List<TankerDetailsRequests>? tankerDetailsRequests,
    ReciptDetailsReq? reciptDetailsReq,
    PredecantationdensityReq? predecantationdensityReq,
    PredecantationdensityReq? postDecantationDensityReq,
  }) {
    return CreateDensityRegisterModel(
      densityDetailsRequest:
          densityDetailsRequest ?? this.densityDetailsRequest,
      tankerDetailsRequests:
          tankerDetailsRequests ?? this.tankerDetailsRequests,
      reciptDetailsReq: reciptDetailsReq ?? this.reciptDetailsReq,
      predecantationdensityReq:
          predecantationdensityReq ?? this.predecantationdensityReq,
      postDecantationDensityReq:
          postDecantationDensityReq ?? this.postDecantationDensityReq,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (densityDetailsRequest != null) {
      data['densityDetailsRequest'] = densityDetailsRequest!.toJson();
    }
    if (tankerDetailsRequests != null) {
      data['tankerDetailsRequests'] =
          tankerDetailsRequests!.map((v) => v.toJson()).toList();
    }
    if (reciptDetailsReq != null) {
      data['reciptDetailsReq'] = reciptDetailsReq!.toJson();
    }
    if (predecantationdensityReq != null) {
      data['predecantationdensityReq'] = predecantationdensityReq!.toJson();
    }
    if (postDecantationDensityReq != null) {
      data['postDecantationDensityReq'] = postDecantationDensityReq!.toJson();
    }
    return data;
  }
}

class DensityDetailsRequest {
  int? id;
  String? date;
  String? fuelType;
  String? remark;
  int? petrolpumpId;
  int? userId;

  DensityDetailsRequest({
    this.id,
    this.date,
    this.fuelType,
    this.remark,
    this.petrolpumpId,
    this.userId,
  });

  DensityDetailsRequest.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    date = json['date'];
    fuelType = json['fuelType'];
    remark = json['remark'];
    petrolpumpId = json['petrolpumpId'];
    userId = json['userId'];
  }

  DensityDetailsRequest copyWith({
    int? id,
    String? date,
    String? fuelType,
    String? remark,
    int? petrolpumpId,
    int? userId,
  }) {
    return DensityDetailsRequest(
      id: id ?? this.id,
      date: date ?? this.date,
      fuelType: fuelType ?? this.fuelType,
      remark: remark ?? this.remark,
      petrolpumpId: petrolpumpId ?? this.petrolpumpId,
      userId: userId ?? this.userId,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['date'] = date;
    data['fuelType'] = fuelType;
    data['remark'] = remark;
    data['petrolpumpId'] = petrolpumpId;
    data['userId'] = userId;
    return data;
  }
}

class TankerDetailsRequests {
  String? tankName;
  String? observedDensity;
  String? observedTemp;
  String? densityAt15degCel;

  TankerDetailsRequests({
    this.tankName,
    this.observedDensity,
    this.observedTemp,
    this.densityAt15degCel,
  });

  TankerDetailsRequests.fromJson(Map<String, dynamic> json) {
    tankName = json['tankName'];
    observedDensity = json['observedDensity'];
    observedTemp = json['observedTemp'];
    densityAt15degCel = json['densityAt15degCel'];
  }

  TankerDetailsRequests copyWith({
    String? tankName,
    String? observedDensity,
    String? observedTemp,
    String? densityAt15degCel,
  }) {
    return TankerDetailsRequests(
      tankName: tankName ?? this.tankName,
      observedDensity: observedDensity ?? this.observedDensity,
      observedTemp: observedTemp ?? this.observedTemp,
      densityAt15degCel: densityAt15degCel ?? this.densityAt15degCel,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['tankName'] = tankName;
    data['observedDensity'] = observedDensity;
    data['observedTemp'] = observedTemp;
    data['densityAt15degCel'] = densityAt15degCel;
    return data;
  }
}

class ReciptDetailsReq {
  double? receiptQuantity;
  String? chamber1;
  String? chamber2;
  String? chamber3;
  String? chamber4;
  String? density15DegCelPerChalan;

  ReciptDetailsReq({
    this.receiptQuantity,
    this.chamber1,
    this.chamber2,
    this.chamber3,
    this.chamber4,
    this.density15DegCelPerChalan,
  });

  ReciptDetailsReq.fromJson(Map<String, dynamic> json) {
    receiptQuantity = json['receiptQuantity'];
    chamber1 = json['chamber1'];
    chamber2 = json['chamber2'];
    chamber3 = json['chamber3'];
    chamber4 = json['chamber4'];
    density15DegCelPerChalan = json['density15DegCelPerChalan'];
  }

  ReciptDetailsReq copyWith({
    double? receiptQuantity,
    String? chamber1,
    String? chamber2,
    String? chamber3,
    String? chamber4,
    String? density15DegCelPerChalan,
  }) {
    return ReciptDetailsReq(
      receiptQuantity: receiptQuantity ?? this.receiptQuantity,
      chamber1: chamber1 ?? this.chamber1,
      chamber2: chamber2 ?? this.chamber2,
      chamber3: chamber3 ?? this.chamber3,
      chamber4: chamber4 ?? this.chamber4,
      density15DegCelPerChalan:
          density15DegCelPerChalan ?? this.density15DegCelPerChalan,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['receiptQuantity'] = receiptQuantity;
    data['chamber1'] = chamber1;
    data['chamber2'] = chamber2;
    data['chamber3'] = chamber3;
    data['chamber4'] = chamber4;
    data['density15DegCelPerChalan'] = density15DegCelPerChalan;
    return data;
  }
}

class PredecantationdensityReq {
  String? observedDensity;
  String? observedTempreture;
  String? densityAt15DegCel;

  PredecantationdensityReq({
    this.observedDensity,
    this.observedTempreture,
    this.densityAt15DegCel,
  });

  PredecantationdensityReq.fromJson(Map<String, dynamic> json) {
    observedDensity = json['observedDensity'];
    observedTempreture = json['observedTempreture'];
    densityAt15DegCel = json['densityAt15DegCel'];
  }

  PredecantationdensityReq copyWith({
    String? observedDensity,
    String? observedTempreture,
    String? densityAt15DegCel,
  }) {
    return PredecantationdensityReq(
      observedDensity: observedDensity ?? this.observedDensity,
      observedTempreture: observedTempreture ?? this.observedTempreture,
      densityAt15DegCel: densityAt15DegCel ?? this.densityAt15DegCel,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['observedDensity'] = observedDensity;
    data['observedTempreture'] = observedTempreture;
    data['densityAt15DegCel'] = densityAt15DegCel;
    return data;
  }
}


// class CreateDensityRegisterModel {
//   DensityDetailsRequest? densityDetailsRequest;
//   List<TankerDetailsRequests>? tankerDetailsRequests;
//   ReciptDetailsReq? reciptDetailsReq;
//   PredecantationdensityReq? predecantationdensityReq;
//   PredecantationdensityReq? postDecantationDensityReq;

//   CreateDensityRegisterModel(
//       {this.densityDetailsRequest,
//       this.tankerDetailsRequests,
//       this.reciptDetailsReq,
//       this.predecantationdensityReq,
//       this.postDecantationDensityReq});

//   CreateDensityRegisterModel.fromJson(Map<String, dynamic> json) {
//     densityDetailsRequest = json['densityDetailsRequest'] != null
//         ? new DensityDetailsRequest.fromJson(json['densityDetailsRequest'])
//         : null;
//     if (json['tankerDetailsRequests'] != null) {
//       tankerDetailsRequests = <TankerDetailsRequests>[];
//       json['tankerDetailsRequests'].forEach((v) {
//         tankerDetailsRequests!.add(new TankerDetailsRequests.fromJson(v));
//       });
//     }
//     reciptDetailsReq = json['reciptDetailsReq'] != null
//         ? new ReciptDetailsReq.fromJson(json['reciptDetailsReq'])
//         : null;
//     predecantationdensityReq = json['predecantationdensityReq'] != null
//         ? new PredecantationdensityReq.fromJson(
//             json['predecantationdensityReq'])
//         : null;
//     postDecantationDensityReq = json['postDecantationDensityReq'] != null
//         ? new PredecantationdensityReq.fromJson(
//             json['postDecantationDensityReq'])
//         : null;
//   }

//   CreateDensityRegisterModel copyWith({
//     DensityDetailsRequest? densityDetailsRequest,
//     List<TankerDetailsRequests>? tankerDetailsRequests,
//     ReciptDetailsReq? reciptDetailsReq,
//     PredecantationdensityReq? predecantationdensityReq,
//     PredecantationdensityReq? postDecantationDensityReq,
//   }) {
//     return CreateDensityRegisterModel(
//       densityDetailsRequest:
//           densityDetailsRequest ?? this.densityDetailsRequest,
//       tankerDetailsRequests:
//           tankerDetailsRequests ?? this.tankerDetailsRequests,
//       reciptDetailsReq: reciptDetailsReq ?? this.reciptDetailsReq,
//       predecantationdensityReq:
//           predecantationdensityReq ?? this.predecantationdensityReq,
//       postDecantationDensityReq:
//           postDecantationDensityReq ?? this.postDecantationDensityReq,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     if (this.densityDetailsRequest != null) {
//       data['densityDetailsRequest'] = this.densityDetailsRequest!.toJson();
//     }
//     if (this.tankerDetailsRequests != null) {
//       data['tankerDetailsRequests'] =
//           this.tankerDetailsRequests!.map((v) => v.toJson()).toList();
//     }
//     if (this.reciptDetailsReq != null) {
//       data['reciptDetailsReq'] = this.reciptDetailsReq!.toJson();
//     }
//     if (this.predecantationdensityReq != null) {
//       data['predecantationdensityReq'] =
//           this.predecantationdensityReq!.toJson();
//     }
//     if (this.postDecantationDensityReq != null) {
//       data['postDecantationDensityReq'] =
//           this.postDecantationDensityReq!.toJson();
//     }
//     return data;
//   }
// }

// class DensityDetailsRequest {
//   int? id;
//   String? date;
//   String? fuelType;
//   String? remark;
//   int? petrolpumpId;
//   int? userId;

//   DensityDetailsRequest(
//       {this.id,
//       this.date,
//       this.fuelType,
//       this.remark,
//       this.petrolpumpId,
//       this.userId});

//   DensityDetailsRequest.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     date = json['date'];
//     fuelType = json['fuelType'];
//     remark = json['remark'];
//     petrolpumpId = json['petrolpumpId'];
//     userId = json['userId'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['date'] = this.date;
//     data['fuelType'] = this.fuelType;
//     data['remark'] = this.remark;
//     data['petrolpumpId'] = this.petrolpumpId;
//     data['userId'] = this.userId;
//     return data;
//   }
// }

// class TankerDetailsRequests {
//   String? tankName;
//   String? observedDensity;
//   String? observedTemp;
//   String? densityAt15degCel;

//   TankerDetailsRequests(
//       {this.tankName,
//       this.observedDensity,
//       this.observedTemp,
//       this.densityAt15degCel});

//   TankerDetailsRequests.fromJson(Map<String, dynamic> json) {
//     tankName = json['tankName'];
//     observedDensity = json['observedDensity'];
//     observedTemp = json['observedTemp'];
//     densityAt15degCel = json['densityAt15degCel'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['tankName'] = this.tankName;
//     data['observedDensity'] = this.observedDensity;
//     data['observedTemp'] = this.observedTemp;
//     data['densityAt15degCel'] = this.densityAt15degCel;
//     return data;
//   }
// }

// class ReciptDetailsReq {
//   double? receiptQuantity;
//   String? chamber1;
//   String? chamber2;
//   String? chamber3;
//   String? chamber4;
//   String? density15DegCelPerChalan;

//   ReciptDetailsReq({
//     this.receiptQuantity,
//     this.chamber1,
//     this.chamber2,
//     this.chamber3,
//     this.chamber4,
//     this.density15DegCelPerChalan,
//   });

//   ReciptDetailsReq.fromJson(Map<String, dynamic> json) {
//     receiptQuantity = json['receiptQuantity'];
//     chamber1 = json['chamber1'];
//     chamber2 = json['chamber2'];
//     chamber3 = json['chamber3'];
//     chamber4 = json['chamber4'];
//     density15DegCelPerChalan = json['density15DegCelPerChalan'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['receiptQuantity'] = this.receiptQuantity;
//     data['chamber1'] = this.chamber1;
//     data['chamber2'] = this.chamber2;
//     data['chamber3'] = this.chamber3;
//     data['chamber4'] = this.chamber4;
//     data['density15DegCelPerChalan'] = this.density15DegCelPerChalan;
//     return data;
//   }
// }

// class PredecantationdensityReq {
//   String? observedDensity;
//   String? observedTempreture;
//   String? densityAt15DegCel;

//   PredecantationdensityReq(
//       {this.observedDensity, this.observedTempreture, this.densityAt15DegCel});

//   PredecantationdensityReq.fromJson(Map<String, dynamic> json) {
//     observedDensity = json['observedDensity'];
//     observedTempreture = json['observedTempreture'];
//     densityAt15DegCel = json['densityAt15DegCel'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['observedDensity'] = this.observedDensity;
//     data['observedTempreture'] = this.observedTempreture;
//     data['densityAt15DegCel'] = this.densityAt15DegCel;
//     return data;
//   }
// }
