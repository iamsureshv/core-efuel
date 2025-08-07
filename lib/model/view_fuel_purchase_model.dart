class ViewNonFuelPurchase {
  int? petrolPumpId;
  String? invoicePdf;
  String? invoicePdfFileName;
  FuelData? fuelData;

  List<FuelTypes>? fuelTypes;

  ViewNonFuelPurchase(
      {this.petrolPumpId,
      this.invoicePdf,
      this.invoicePdfFileName,
      this.fuelData,
      this.fuelTypes});

  ViewNonFuelPurchase.fromJson(Map<String, dynamic> json) {
    petrolPumpId = json['petrolPumpId'];
    invoicePdf = json['invoicePdf'];
    invoicePdfFileName = json['invoicePdfFileName'];
    fuelData = json['fuelData'] != null
        ? new FuelData.fromJson(json['fuelData'])
        : null;
    if (json['fuelTypes'] != null) {
      fuelTypes = <FuelTypes>[];
      json['fuelTypes'].forEach((v) {
        fuelTypes!.add(new FuelTypes.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['petrolPumpId'] = this.petrolPumpId;
    data['invoicePdf'] = this.invoicePdf;
    data['invoicePdfFileName'] = this.invoicePdfFileName;
    if (this.fuelData != null) {
      data['fuelData'] = this.fuelData!.toJson();
    }
    if (this.fuelTypes != null) {
      data['fuelTypes'] = this.fuelTypes!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FuelData {
  String? vendorName;
  String? invoiceDate;
  String? deliveryDate;
  String? invoiceNo;
  double? roundOff;
  double? invoiceAmount;
  int? purchaseId;

  FuelData(
      {this.vendorName,
      this.invoiceDate,
      this.deliveryDate,
      this.invoiceNo,
      this.roundOff,
      this.invoiceAmount,
      this.purchaseId});

  FuelData.fromJson(Map<String, dynamic> json) {
    vendorName = json['vendorName'] ?? "";
    invoiceDate = json['invoiceDate'] ?? "";
    deliveryDate = json['deliveryDate'] ?? "";
    invoiceNo = json['invoiceNo'] ?? 0;
    roundOff = json['roundOff'] ?? 0.0;
    invoiceAmount = json['invoiceAmount'] ?? 0.0;
    purchaseId = json['purchaseId'] ?? 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['vendorName'] = this.vendorName;
    data['invoiceDate'] = this.invoiceDate;
    data['deliveryDate'] = this.deliveryDate;
    data['invoiceNo'] = this.invoiceNo;
    data['invoiceAmount'] = this.invoiceAmount;
    data['roundOff'] = this.roundOff;
    data['purchaseId'] = this.purchaseId;
    return data;
  }
}

class FuelTypes {
  int? id;
  String? fuelType;
  double? litres;
  double? baseValue;
  double? vat;
  double? tcs;
  double? amount;

  FuelTypes(
      {this.id,
      this.fuelType,
      this.litres,
      this.baseValue,
      this.vat,
      this.tcs,
      this.amount});

  FuelTypes.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    fuelType = json['fuelType'] ?? "";
    litres = json['litres'] ?? 0.0;
    baseValue = json['baseValue'] ?? 0.0;
    vat = json['vat'] ?? 0.0;
    tcs = json['tcs'] ?? 0.0;
    amount = json['amount'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fuelType'] = this.fuelType;
    data['litres'] = this.litres;
    data['baseValue'] = this.baseValue;
    data['vat'] = this.vat;
    data['tcs'] = this.tcs;
    data['amount'] = this.amount;
    return data;
  }
}
