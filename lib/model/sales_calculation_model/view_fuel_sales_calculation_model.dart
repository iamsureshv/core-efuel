class ViewFuelSalesCalcualtionModel {
  Data? data;
  String? status;

  ViewFuelSalesCalcualtionModel({this.data, this.status});

  ViewFuelSalesCalcualtionModel.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['status'] = this.status;
    return data;
  }
}

class Data {
  String? dispensingUnitNo;
  String? receiptCopy;
  String? receiptCopyFilePath;
  List<Sales>? sales;
  List<ClosingVolumeResponses>? closingVolumeResponses;

  Data({this.dispensingUnitNo, this.receiptCopy, this.sales});

  Data.fromJson(Map<String, dynamic> json) {
    dispensingUnitNo = json['dispensingUnitNo'];
    receiptCopy = json['receiptCopy'];
    receiptCopyFilePath = json['receiptCopyFilePath'];
    if (json['sales'] != null) {
      sales = <Sales>[];
      json['sales'].forEach((v) {
        sales!.add(new Sales.fromJson(v));
      });
    }
    if (json['closingVolumeResponses'] != null) {
      closingVolumeResponses = <ClosingVolumeResponses>[];
      json['closingVolumeResponses'].forEach((v) {
        closingVolumeResponses!.add(new ClosingVolumeResponses.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['dispensingUnitNo'] = this.dispensingUnitNo;
    data['receiptCopy'] = this.receiptCopy;
    data['receiptCopyFilePath'] = this.receiptCopyFilePath;

    if (this.sales != null) {
      data['sales'] = this.sales!.map((v) => v.toJson()).toList();
    }
    if (this.closingVolumeResponses != null) {
      data['closingVolumeResponses'] =
          this.closingVolumeResponses!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ClosingVolumeResponses {
  String? fuelType;
  double? closingVolume;

  ClosingVolumeResponses({this.fuelType, this.closingVolume});

  ClosingVolumeResponses.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    closingVolume = json['closingVolume'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    data['closingVolume'] = this.closingVolume;
    return data;
  }
}

class Sales {
  int? nozzleId;
  double? closingNozzleReading;
  double? openingNozzleReading;
  double? salesVolume;
  double? salesAmount;
  double? cumulativeVolume;

  Sales(
      {this.nozzleId,
      this.closingNozzleReading,
      this.openingNozzleReading,
      this.salesVolume,
      this.salesAmount,
      this.cumulativeVolume});

  Sales.fromJson(Map<String, dynamic> json) {
    nozzleId = json['nozzleId'];
    closingNozzleReading = json['closingNozzleReading'];
    openingNozzleReading = json['openingNozzleReading'];
    salesVolume = json['salesVolume'];
    salesAmount = json['salesAmount'];
    cumulativeVolume = json['cumulativeVolume'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['nozzleId'] = this.nozzleId;
    data['closingNozzleReading'] = this.closingNozzleReading;
    data['openingNozzleReading'] = this.openingNozzleReading;
    data['salesVolume'] = this.salesVolume;
    data['salesAmount'] = this.salesAmount;
    data['cumulativeVolume'] = this.cumulativeVolume;
    return data;
  }
}
