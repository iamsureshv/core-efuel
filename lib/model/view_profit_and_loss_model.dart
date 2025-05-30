class ViewProfitAndLossModel {
  String? status;
  String? message;
  Data? data;

  ViewProfitAndLossModel({this.status, this.message, this.data});

  ViewProfitAndLossModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  double? dealerMargin;
  double? profitAndLoss;
  double? miscellaneous;
  double? totalFuelRevenue;
  double? totalNonFuelRevenue;
  double? totalExpense;
  List<FuelResponseForProfitLosses>? fuelResponseForProfitLosses;
  List<NonFuelResponseForProfitLosses>? nonFuelResponseForProfitLosses;
  List<ExpenseResponseForProfitLosses>? expenseResponseForProfitLosses;

  Data(
      {this.id,
      this.dealerMargin,
      this.profitAndLoss,
      this.miscellaneous,
      this.totalFuelRevenue,
      this.totalNonFuelRevenue,
      this.totalExpense,
      this.fuelResponseForProfitLosses,
      this.nonFuelResponseForProfitLosses,
      this.expenseResponseForProfitLosses});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    dealerMargin = json['dealerMargin'];
    profitAndLoss = json['profitAndLoss'];
    miscellaneous = json['miscellaneous'];
    totalFuelRevenue = json['totalFuelRevenue'];
    totalNonFuelRevenue = json['totalNonFuelRevenue'];
    totalExpense = json['totalExpense'];
    if (json['fuelResponseForProfitLosses'] != null) {
      fuelResponseForProfitLosses = <FuelResponseForProfitLosses>[];
      json['fuelResponseForProfitLosses'].forEach((v) {
        fuelResponseForProfitLosses!
            .add(new FuelResponseForProfitLosses.fromJson(v));
      });
    }
    if (json['nonFuelResponseForProfitLosses'] != null) {
      nonFuelResponseForProfitLosses = <NonFuelResponseForProfitLosses>[];
      json['nonFuelResponseForProfitLosses'].forEach((v) {
        nonFuelResponseForProfitLosses!
            .add(new NonFuelResponseForProfitLosses.fromJson(v));
      });
    }
    if (json['expenseResponseForProfitLosses'] != null) {
      expenseResponseForProfitLosses = <ExpenseResponseForProfitLosses>[];
      json['expenseResponseForProfitLosses'].forEach((v) {
        expenseResponseForProfitLosses!
            .add(new ExpenseResponseForProfitLosses.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['dealerMargin'] = this.dealerMargin;
    data['profitAndLoss'] = this.profitAndLoss;
    data['miscellaneous'] = this.miscellaneous;
    data['totalFuelRevenue'] = this.totalFuelRevenue;
    data['totalNonFuelRevenue'] = this.totalNonFuelRevenue;
    data['totalExpense'] = this.totalExpense;
    if (this.fuelResponseForProfitLosses != null) {
      data['fuelResponseForProfitLosses'] =
          this.fuelResponseForProfitLosses!.map((v) => v.toJson()).toList();
    }
    if (this.nonFuelResponseForProfitLosses != null) {
      data['nonFuelResponseForProfitLosses'] =
          this.nonFuelResponseForProfitLosses!.map((v) => v.toJson()).toList();
    }
    if (this.expenseResponseForProfitLosses != null) {
      data['expenseResponseForProfitLosses'] =
          this.expenseResponseForProfitLosses!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FuelResponseForProfitLosses {
  int? id;
  String? fuelType;
  double? saleVolume;
  double? sellerMargin;

  FuelResponseForProfitLosses(
      {this.id, this.fuelType, this.saleVolume, this.sellerMargin});

  FuelResponseForProfitLosses.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fuelType = json['fuelType'];
    saleVolume = json['saleVolume'];
    sellerMargin = json['sellerMargin'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fuelType'] = this.fuelType;
    data['saleVolume'] = this.saleVolume;
    data['sellerMargin'] = this.sellerMargin;
    return data;
  }
}

class NonFuelResponseForProfitLosses {
  int? id;
  String? productCategory;
  double? totalPrice;

  NonFuelResponseForProfitLosses(
      {this.id, this.productCategory, this.totalPrice});

  NonFuelResponseForProfitLosses.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    productCategory = json['productCategory'];
    totalPrice = json['totalPrice'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['productCategory'] = this.productCategory;
    data['totalPrice'] = this.totalPrice;
    return data;
  }
}

class ExpenseResponseForProfitLosses {
  int? id;
  String? expenseType;
  double? totalAmount;

  ExpenseResponseForProfitLosses({this.id, this.expenseType, this.totalAmount});

  ExpenseResponseForProfitLosses.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    expenseType = json['expenseType'];
    totalAmount = json['totalAmount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['expenseType'] = this.expenseType;
    data['totalAmount'] = this.totalAmount;
    return data;
  }
}