class ViewShiftDataModel {
  int? shiftId;
  String? shiftStartTime;
  String? shiftEndTime;
  String? status;
  String? month;
  String? shiftStartDay;
  String? shiftEndDay;
  String? shiftStartSelfie;
  String? shiftEndSelfie;
  String? latitude;
  String? longitude;
  List<Leaves>? leaves;

  ViewShiftDataModel(
      {this.shiftId,
      this.shiftStartTime,
      this.shiftEndTime,
      this.status,
      this.month,
      this.shiftStartDay,
      this.shiftEndDay,
      this.shiftStartSelfie,
      this.shiftEndSelfie,
      this.latitude,
      this.longitude,
      this.leaves});

  ViewShiftDataModel.fromJson(Map<String, dynamic> json) {
    shiftId = json['shiftId'] ?? 0;
    shiftStartTime = json['shiftStartTime'] ?? "";
    shiftEndTime = json['shiftEndTime'] ?? "";
    status = json['status'] ?? "";
    month = json['month'] ?? "";
    shiftStartDay = json['shiftStartDay'] ?? "";
    shiftEndDay = json['shiftEndDay'] ?? "";
    shiftStartSelfie = json['shiftStartSelfie'] ?? "";
    shiftEndSelfie = json['shiftEndSelfie'] ?? "";
    latitude = json['latitude'] ?? "";
    longitude = json['longitude'] ?? "";
    if (json['leaves'] != null) {
      leaves = <Leaves>[];
      json['leaves'].forEach((v) {
        leaves!.add(new Leaves.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['shiftId'] = this.shiftId;
    data['shiftStartTime'] = this.shiftStartTime;
    data['shiftEndTime'] = this.shiftEndTime;
    data['status'] = this.status;
    data['month'] = this.month;
    data['shiftStartDay'] = this.shiftStartDay;
    data['shiftEndDay'] = this.shiftEndDay;
    data['shiftStartSelfie'] = this.shiftStartSelfie;
    data['shiftEndSelfie'] = this.shiftEndSelfie;
    data['latitude'] = this.latitude;
    data['longitude'] = this.longitude;
    if (this.leaves != null) {
      data['leaves'] = this.leaves!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Leaves {
  String? type;
  String? startTime;
  String? endTime;
  String? purpose;

  Leaves({this.type, this.startTime, this.endTime, this.purpose});

  Leaves.fromJson(Map<String, dynamic> json) {
    type = json['type'] ?? "";
    startTime = json['startTime'] ?? "";
    endTime = json['endTime'] ?? "";
    purpose = json['purpose'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['type'] = this.type;
    data['startTime'] = this.startTime;
    data['endTime'] = this.endTime;
    data['purpose'] = this.purpose;
    return data;
  }
}



// class ViewShiftDataModel {
//   int? shiftId;
//   String? shiftStartTime;
//   String? shiftEndTime;
//   String? status;
//   String? month;
//   String? shiftStartDay;
//   String? shiftEndDay;
//   String? shiftStartSelfie;
//   String? shiftEndSelfie;
//   String? latitude;
//   String? longitude;
//   List<Leaves>? leaves;

//   ViewShiftDataModel(
//       {this.shiftId,
//       this.shiftStartTime,
//       this.shiftEndTime,
//       this.status,
//       this.month,
//       this.shiftStartDay,
//       this.shiftEndDay,
//       this.shiftStartSelfie,
//       this.shiftEndSelfie,
//       this.latitude,
//       this.longitude,
//       this.leaves});

//   ViewShiftDataModel.fromJson(Map<String, dynamic> json) {
//     shiftId = json['shiftId'] ?? 0;
//     shiftStartTime = json['shiftStartTime'] ?? "";
//     shiftEndTime = json['shiftEndTime'] ?? "";
//     status = json['status'] ?? "";
//     month = json['month'] ?? "";
//     shiftStartDay = json['shiftStartDay'] ?? "";
//     shiftEndDay = json['shiftEndDay'] ?? "";
//     shiftStartSelfie = json['shiftStartSelfie'] ?? "";
//     shiftEndSelfie = json['shiftEndSelfie'] ?? "";
//     latitude = json['latitude'] ?? "";
//     longitude = json['longitude'] ?? "";
//     if (json['leaves'] != null) {
//       leaves = <Leaves>[];
//       json['leaves'].forEach((v) {
//         leaves!.add(new Leaves.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['shiftId'] = this.shiftId;
//     data['shiftStartTime'] = this.shiftStartTime;
//     data['shiftEndTime'] = this.shiftEndTime;
//     data['status'] = this.status;
//     data['month'] = this.month;
//     data['shiftStartDay'] = this.shiftStartDay;
//     data['shiftEndDay'] = this.shiftEndDay;
//     data['shiftStartSelfie'] = this.shiftStartSelfie;
//     data['shiftEndSelfie'] = this.shiftEndSelfie;
//     data['latitude'] = this.latitude;
//     data['longitude'] = this.longitude;
//     if (this.leaves != null) {
//       data['leaves'] = this.leaves!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class Leaves {
//   String? type;
//   String? startTime;
//   String? endTime;
//   String? purpose;

//   Leaves({this.type, this.startTime, this.endTime, this.purpose});

//   Leaves.fromJson(Map<String, dynamic> json) {
//     type = json['type'];
//     startTime = json['startTime'];
//     endTime = json['endTime'];
//     purpose = json['purpose'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['type'] = this.type;
//     data['startTime'] = this.startTime;
//     data['endTime'] = this.endTime;
//     data['purpose'] = this.purpose;
//     return data;
//   }
// }
