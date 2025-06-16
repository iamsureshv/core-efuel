class ReportSummaryModel {
  Data? data;
  String? status;

  ReportSummaryModel({this.data, this.status});

  ReportSummaryModel.fromJson(Map<String, dynamic> json) {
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
  double? openingBalance;
  List<FuelSaleResponses>? fuelSaleResponses;
  List<NonFuelSaleResponses>? nonFuelSaleResponses;
  double? creditPaymentReceived;
  double? creditGiven;
  double? total;
  double? onlinePayment;
  double? onlinePaymentWithoutTotal;
  double? closingBalance;
  double? expenses;

  Data(
      {this.openingBalance,
      this.fuelSaleResponses,
      this.nonFuelSaleResponses,
      this.creditPaymentReceived,
      this.creditGiven,
      this.total,
      this.onlinePayment,
      this.onlinePaymentWithoutTotal,
      this.closingBalance,
      this.expenses});

  Data.fromJson(Map<String, dynamic> json) {
    openingBalance = json['openingBalance'];
    if (json['fuelSaleResponses'] != null) {
      fuelSaleResponses = <FuelSaleResponses>[];
      json['fuelSaleResponses'].forEach((v) {
        fuelSaleResponses!.add(new FuelSaleResponses.fromJson(v));
      });
    }
    if (json['nonFuelSaleResponses'] != null) {
      nonFuelSaleResponses = <NonFuelSaleResponses>[];
      json['nonFuelSaleResponses'].forEach((v) {
        nonFuelSaleResponses!.add(new NonFuelSaleResponses.fromJson(v));
      });
    }
    creditPaymentReceived = json['creditPaymentReceived'];
    creditGiven = json['creditGiven'];
    total = json['total'];
    onlinePayment = json['onlinePayment'];
    onlinePaymentWithoutTotal = json['onlinePaymentWithoutTotal'];
    closingBalance = json['closingBalance'];
    expenses = json['expenses'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['openingBalance'] = this.openingBalance;
    if (this.fuelSaleResponses != null) {
      data['fuelSaleResponses'] =
          this.fuelSaleResponses!.map((v) => v.toJson()).toList();
    }
    if (this.nonFuelSaleResponses != null) {
      data['nonFuelSaleResponses'] =
          this.nonFuelSaleResponses!.map((v) => v.toJson()).toList();
    }
    data['creditPaymentReceived'] = this.creditPaymentReceived;
    data['creditGiven'] = this.creditGiven;
    data['total'] = this.total;
    data['onlinePayment'] = this.onlinePayment;
    data['onlinePaymentWithoutTotal'] = this.onlinePaymentWithoutTotal;
    data['closingBalance'] = this.closingBalance;
    data['expenses'] = this.expenses;
    return data;
  }
}

class FuelSaleResponses {
  String? fuelType;
  double? quantity;
  double? salesAmount;

  FuelSaleResponses({this.fuelType, this.quantity, this.salesAmount});

  FuelSaleResponses.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    quantity = json['quantity'];
    salesAmount = json['salesAmount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    data['quantity'] = this.quantity;
    data['salesAmount'] = this.salesAmount;
    return data;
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
    id = json['id'];
    productCategory = json['productCategory'];
    uomQty = json['uomQty'];
    paymentType = json['paymentType'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['productCategory'] = this.productCategory;
    data['uomQty'] = this.uomQty;
    data['paymentType'] = this.paymentType;
    data['total'] = this.total;
    return data;
  }
}
