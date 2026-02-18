import 'package:efuelsoft/common/app_imports.dart';

class CreateSalesCalculationModel {
  double? openingBalance;
  List<FuelSaleRequests>? fuelSaleRequests;
  List<SalePaymentInputs>? salePaymentInputs;
  List<UpiPaymentInputs>? upiPaymentInputs;
  List<ClosingVolumeInputs>? closingVolumeInputs;
  double? totalAmount;

  CreateSalesCalculationModel(
      {this.openingBalance,
      this.fuelSaleRequests,
      this.salePaymentInputs,
      this.upiPaymentInputs,
      this.closingVolumeInputs,
      this.totalAmount});

  CreateSalesCalculationModel.fromJson(Map<String, dynamic> json) {
    openingBalance = json['openingBalance'];
    if (json['fuelSaleRequests'] != null) {
      fuelSaleRequests = <FuelSaleRequests>[];
      json['fuelSaleRequests'].forEach((v) {
        fuelSaleRequests!.add(new FuelSaleRequests.fromJson(v));
      });
    }
    if (json['salePaymentInputs'] != null) {
      salePaymentInputs = <SalePaymentInputs>[];
      json['salePaymentInputs'].forEach((v) {
        salePaymentInputs!.add(new SalePaymentInputs.fromJson(v));
      });
    }
    if (json['upiPaymentInputs'] != null) {
      upiPaymentInputs = <UpiPaymentInputs>[];
      json['upiPaymentInputs'].forEach((v) {
        upiPaymentInputs!.add(new UpiPaymentInputs.fromJson(v));
      });
    }
    if (json['closingVolumeInputs'] != null) {
      closingVolumeInputs = <ClosingVolumeInputs>[];
      json['closingVolumeInputs'].forEach((v) {
        closingVolumeInputs!.add(new ClosingVolumeInputs.fromJson(v));
      });
    }
    totalAmount = json['totalAmount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['openingBalance'] = this.openingBalance;
    if (this.fuelSaleRequests != null) {
      data['fuelSaleRequests'] =
          this.fuelSaleRequests!.map((v) => v.toJson()).toList();
    }
    if (this.salePaymentInputs != null) {
      data['salePaymentInputs'] =
          this.salePaymentInputs!.map((v) => v.toJson()).toList();
    }
    if (this.upiPaymentInputs != null) {
      data['upiPaymentInputs'] =
          this.upiPaymentInputs!.map((v) => v.toJson()).toList();
    }
    if (this.closingVolumeInputs != null) {
      data['closingVolumeInputs'] =
          this.closingVolumeInputs!.map((v) => v.toJson()).toList();
    }
    data['totalAmount'] = this.totalAmount;

    return data;
  }

  Map<String, dynamic> toUpdateJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.fuelSaleRequests != null) {
      data['fuelSaleRequests'] =
          this.fuelSaleRequests!.map((v) => v.toJson()).toList();
    }
    if (this.salePaymentInputs != null) {
      data['salePaymentInputs'] =
          this.salePaymentInputs!.map((v) => v.toJson()).toList();
    }
    if (this.upiPaymentInputs != null) {
      data['upiPaymentInputs'] =
          this.upiPaymentInputs!.map((v) => v.toJson()).toList();
    }
    if (this.closingVolumeInputs != null) {
      data['closingVolumeInputs'] =
          this.closingVolumeInputs!.map((v) => v.toJson()).toList();
    }
    data['totalAmount'] = this.totalAmount;
    return data;
  }
}

class FuelSaleRequests {
  int? id;
  String? dispensingUnit;
  String? receiptCopy;
  String? date;
  String? time;
  List<NozzleReadings>? nozzleReadings;

  FuelSaleRequests(
      {this.id,
      this.dispensingUnit,
      this.receiptCopy,
      this.date,
      this.time,
      this.nozzleReadings});

  FuelSaleRequests.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    dispensingUnit = json['dispensingUnit'];
    receiptCopy = json['receiptCopy'] ?? "";
    date = json['date'];
    time = json['time'];
    if (json['nozzleReadings'] != null) {
      nozzleReadings = <NozzleReadings>[];
      json['nozzleReadings'].forEach((v) {
        nozzleReadings!.add(new NozzleReadings.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['dispensingUnit'] = this.dispensingUnit;
    data['receiptCopy'] = this.receiptCopy;
    data['date'] = this.date;
    data['time'] = this.time;
    if (this.nozzleReadings != null) {
      data['nozzleReadings'] =
          this.nozzleReadings!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  @override
  String toString() {
    return 'FuelSaleRequests(id: $id, dispensingUnit: $dispensingUnit, receiptCopy: $receiptCopy, date: $date, time: $time, nozzleReadings: $nozzleReadings)';
  }
}

class NozzleReadings {
  int? id;
  int? nozzleId;
  int? nozzleNumber;
  double? openingReading;
  double? closingReading;
  double? saleVolume;
  double? saleAmount;
  String? fuelType;

  NozzleReadings({
    this.id,
    this.nozzleId,
    this.nozzleNumber,
    this.openingReading,
    this.closingReading,
    this.saleVolume,
    this.saleAmount,
    this.fuelType,
  });

  NozzleReadings.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nozzleId = json['nozzleId'];
    nozzleNumber = json['nozzleNumber'];
    openingReading = (json['openingReading'] as num?)?.toDouble();
    closingReading = (json['closingReading'] as num?)?.toDouble();
    saleVolume = (json['saleVolume'] as num?)?.toDouble();
    saleAmount = (json['saleAmount'] as num?)?.toDouble();
    fuelType = json['fuelType'] ?? "";
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['nozzleId'] = this.nozzleId;
    data['nozzleNumber'] = this.nozzleNumber;
    data['openingReading'] = this.openingReading;
    data['closingReading'] = this.closingReading;
    data['saleVolume'] = this.saleVolume;
    data['saleAmount'] = this.saleAmount;
    data['fuelType'] = this.fuelType;
    return data;
  }
}

class SalePaymentInputs {
  int? paymentId;
  String? paymentType;
  double? amount;
  String? paymentImage;
  String? utrNo;
  double? carryForward;

  SalePaymentInputs(
      {this.paymentId,
      this.paymentType,
      this.amount,
      this.paymentImage,
      this.carryForward,
      this.utrNo});

  SalePaymentInputs.fromJson(Map<String, dynamic> json) {
    paymentId = json['paymentId'] ?? json['id'];
    paymentType = json['paymentType'];
    amount = json['amount'];
    paymentImage = json['paymentImage'];
    utrNo = json['utrNo'];
    carryForward = json['carryForward'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['paymentId'] = this.paymentId;
    data['paymentType'] = this.paymentType;
    data['amount'] = this.amount;
    data['utrNo'] = this.utrNo;
    data['carryForward'] = this.carryForward;
    data['paymentImage'] = this.paymentImage;

    return data;
  }
}

class UpiPaymentInputs {
  int? paymentId;
  final String paymentType;
  final double? amount;
  final double? carryForward;
  final String? paymentImage;

  UpiPaymentInputs({
    this.paymentId,
    required this.paymentType,
    this.amount,
    this.carryForward,
    this.paymentImage,
  });

  // Add this method to safely update fields
  UpiPaymentInputs copyWith({
    String? paymentType,
    double? amount,
    double? carryForward,
    String? paymentImage,
  }) {
    return UpiPaymentInputs(
      paymentType: paymentType ?? this.paymentType,
      amount: amount ?? this.amount,
      carryForward: carryForward ?? this.carryForward,
      paymentImage: paymentImage ?? this.paymentImage,
    );
  }

  // Optional: If you need JSON serialization
  factory UpiPaymentInputs.fromJson(Map<String, dynamic> json) {
    return UpiPaymentInputs(
      paymentId: json['paymentId'] ?? 0,
      paymentType: json['paymentType'] ?? '',
      amount: (json['amount'] as num?)?.toDouble(),
      carryForward: (json['carryForward'] as num?)?.toDouble(),
      paymentImage: json['paymentImage'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'paymentType': paymentType,
      'amount': amount,
      'carryForward': carryForward,
      'paymentImage': paymentImage,
      'paymentId': paymentId,
    };
    // if (paymentId != null) data['paymentId'] = paymentId;
    return data;
  }
}

class ClosingVolumeInputs {
  String? fuelType;
  List<int>? fuelStockIds;
  List<int>? closingVolume;
  List<int>? tankNumbers;

  ClosingVolumeInputs(
      {this.fuelType, this.fuelStockIds, this.closingVolume, this.tankNumbers});

  ClosingVolumeInputs.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    fuelStockIds = json['fuelStockIds'].cast<int>();
    closingVolume = json['closingVolume'].cast<int>();
    tankNumbers = json['tankNumbers'].cast<int>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    data['fuelStockIds'] = this.fuelStockIds;
    data['closingVolume'] = this.closingVolume;
    data['tankNumbers'] = this.tankNumbers;
    return data;
  }
}
