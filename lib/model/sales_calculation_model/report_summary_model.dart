class ReportSummaryModel {
  Data? data;
  String? status;

  ReportSummaryModel({this.data, this.status});

  ReportSummaryModel.fromJson(Map<String, dynamic> json) {
    data = json["data"] == null ? null : Data.fromJson(json["data"]);
    status = json["status"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    if (data != null) {
      _data["data"] = data?.toJson();
    }
    _data["status"] = status;
    return _data;
  }
}

class Data {
  double? openingBalance;
  List<FuelSaleResponses>? fuelSaleResponses;
  List<NonFuelSaleResponses>? nonFuelSaleResponses;
  double? creditPaymentReceived;
  double? creditGiven;
  double? totalSale;
  double? totalPayment;
  double? closingBalance;
  double? advanceSalary;
  double? expenses;

  Data(
      {this.openingBalance,
      this.fuelSaleResponses,
      this.nonFuelSaleResponses,
      this.creditPaymentReceived,
      this.creditGiven,
      this.totalSale,
      this.totalPayment,
      this.closingBalance,
      this.advanceSalary,
      this.expenses});

  Data.fromJson(Map<String, dynamic> json) {
    openingBalance = json["openingBalance"];
    fuelSaleResponses = json["fuelSaleResponses"] == null
        ? null
        : (json["fuelSaleResponses"] as List)
            .map((e) => FuelSaleResponses.fromJson(e))
            .toList();
    nonFuelSaleResponses = json["nonFuelSaleResponses"] == null
        ? null
        : (json["nonFuelSaleResponses"] as List)
            .map((e) => NonFuelSaleResponses.fromJson(e))
            .toList();
    creditPaymentReceived = json["creditPaymentReceived"];
    creditGiven = json["creditGiven"];
    totalSale = json["totalSale"];
    totalPayment = json["totalPayment"];
    closingBalance = json["closingBalance"];
    advanceSalary = json["advanceSalary"];
    expenses = json["expenses"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["openingBalance"] = openingBalance;
    if (fuelSaleResponses != null) {
      _data["fuelSaleResponses"] =
          fuelSaleResponses?.map((e) => e.toJson()).toList();
    }
    if (nonFuelSaleResponses != null) {
      _data["nonFuelSaleResponses"] =
          nonFuelSaleResponses?.map((e) => e.toJson()).toList();
    }
    _data["creditPaymentReceived"] = creditPaymentReceived;
    _data["creditGiven"] = creditGiven;
    _data["totalSale"] = totalSale;
    _data["totalPayment"] = totalPayment;
    _data["closingBalance"] = closingBalance;
    _data["advanceSalary"] = advanceSalary;
    _data["expenses"] = expenses;
    return _data;
  }
}

class NonFuelSaleResponses {
  int? id;
  String? productCategory;
  double? uomQty;
  String? paymentType;
  double? total;

  NonFuelSaleResponses(
      {this.id,
      this.productCategory,
      this.uomQty,
      this.paymentType,
      this.total});

  NonFuelSaleResponses.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    productCategory = json["productCategory"];
    uomQty = json["uomQty"];
    paymentType = json["paymentType"];
    total = json["total"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["id"] = id;
    _data["productCategory"] = productCategory;
    _data["uomQty"] = uomQty;
    _data["paymentType"] = paymentType;
    _data["total"] = total;
    return _data;
  }
}

class FuelSaleResponses {
  String? fuelType;
  double? quantity;
  double? salesAmount;

  FuelSaleResponses({this.fuelType, this.quantity, this.salesAmount});

  FuelSaleResponses.fromJson(Map<String, dynamic> json) {
    fuelType = json["fuelType"];
    quantity = json["quantity"];
    salesAmount = json["salesAmount"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["fuelType"] = fuelType;
    _data["quantity"] = quantity;
    _data["salesAmount"] = salesAmount;
    return _data;
  }

  @override
  String toString() {
    return '$fuelType - $quantity ltr - ₹$salesAmount';
  }
}
