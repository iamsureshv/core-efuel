class ClosingVolumeFuelTypeModel {
  String? fuelType;
  List<int>? tankNumbers;
  List<double?>? closingVolume;
  List<int>? stockIds;

  ClosingVolumeFuelTypeModel(
      {this.fuelType, this.tankNumbers, this.closingVolume, this.stockIds});

  ClosingVolumeFuelTypeModel.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    tankNumbers = json['tankNumbers'].cast<int>();

    closingVolume = (json['closingVolume'] as List?)
            ?.map((e) => e is num ? e.toDouble() : null)
            .toList() ??
        [];
    stockIds = json['stockIds'].cast<int>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    data['tankNumbers'] = this.tankNumbers;
    data['closingVolume'] = closingVolume;
    data['stockIds'] = this.stockIds;
    return data;
  }
}
