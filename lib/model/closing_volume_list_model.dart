// class ClosingVolumeFuelTypeModel {
//   int? id;
//   int? tankNumber;
//   String? fuelType;

//   ClosingVolumeFuelTypeModel({this.id, this.tankNumber, this.fuelType});

//   ClosingVolumeFuelTypeModel.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     tankNumber = json['tankNumber'];
//     fuelType = json['fuelType'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['id'] = this.id;
//     data['tankNumber'] = this.tankNumber;
//     data['fuelType'] = this.fuelType;
//     return data;
//   }
// }
class ClosingVolumeFuelTypeModel {
  String? fuelType;
  List<int>? tankNumbers;
  List<int>? stockIds;

  ClosingVolumeFuelTypeModel({this.fuelType, this.tankNumbers, this.stockIds});

  ClosingVolumeFuelTypeModel.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    tankNumbers = json['tankNumbers'].cast<int>();
    stockIds = json['stockIds'].cast<int>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    data['tankNumbers'] = this.tankNumbers;
    data['stockIds'] = this.stockIds;
    return data;
  }
}
