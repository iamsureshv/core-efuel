class ProfitAndLossByMonthModel {
  String? status;
  String? message;
  Data? data;

  ProfitAndLossByMonthModel({this.status, this.message, this.data});

  ProfitAndLossByMonthModel.fromJson(Map<String, dynamic> json) {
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
  List<FuelResponseForProfitLoss>? fuelResponseForProfitLoss;
  List<NonFuelResponseForProfitLoss>? nonFuelResponseForProfitLoss;
  List<ExpenseResponseForProfitLoss>? expenseResponseForProfitLoss;

  Data(
      {this.fuelResponseForProfitLoss,
      this.nonFuelResponseForProfitLoss,
      this.expenseResponseForProfitLoss});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['fuelResponseForProfitLoss'] != null) {
      fuelResponseForProfitLoss = <FuelResponseForProfitLoss>[];
      json['fuelResponseForProfitLoss'].forEach((v) {
        fuelResponseForProfitLoss!
            .add(new FuelResponseForProfitLoss.fromJson(v));
      });
    }
    if (json['nonFuelResponseForProfitLoss'] != null) {
      nonFuelResponseForProfitLoss = <NonFuelResponseForProfitLoss>[];
      json['nonFuelResponseForProfitLoss'].forEach((v) {
        nonFuelResponseForProfitLoss!
            .add(new NonFuelResponseForProfitLoss.fromJson(v));
      });
    }
    if (json['expenseResponseForProfitLoss'] != null) {
      expenseResponseForProfitLoss = <ExpenseResponseForProfitLoss>[];
      json['expenseResponseForProfitLoss'].forEach((v) {
        expenseResponseForProfitLoss!
            .add(new ExpenseResponseForProfitLoss.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.fuelResponseForProfitLoss != null) {
      data['fuelResponseForProfitLoss'] =
          this.fuelResponseForProfitLoss!.map((v) => v.toJson()).toList();
    }
    if (this.nonFuelResponseForProfitLoss != null) {
      data['nonFuelResponseForProfitLoss'] =
          this.nonFuelResponseForProfitLoss!.map((v) => v.toJson()).toList();
    }
    if (this.expenseResponseForProfitLoss != null) {
      data['expenseResponseForProfitLoss'] =
          this.expenseResponseForProfitLoss!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FuelResponseForProfitLoss {
  String? fuelType;
  double? saleVolume;
  double? sellerMargin;

  FuelResponseForProfitLoss(
      {this.fuelType, this.saleVolume, this.sellerMargin});

  FuelResponseForProfitLoss.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    saleVolume = json['saleVolume'];
    sellerMargin = json['sellerMargin'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    data['saleVolume'] = this.saleVolume;
    data['sellerMargin'] = this.sellerMargin;
    return data;
  }
}

class NonFuelResponseForProfitLoss {
  String? productCategory;
  double? totalPrice;

  NonFuelResponseForProfitLoss({this.productCategory, this.totalPrice});

  NonFuelResponseForProfitLoss.fromJson(Map<String, dynamic> json) {
    productCategory = json['productCategory'];
    totalPrice = json['totalPrice'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['productCategory'] = this.productCategory;
    data['totalPrice'] = this.totalPrice;
    return data;
  }
}

class ExpenseResponseForProfitLoss {
  String? expenseType;
  double? totalAmount;

  ExpenseResponseForProfitLoss({this.expenseType, this.totalAmount});

  ExpenseResponseForProfitLoss.fromJson(Map<String, dynamic> json) {
    expenseType = json['expenseType'];
    totalAmount = json['totalAmount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['expenseType'] = this.expenseType;
    data['totalAmount'] = this.totalAmount;
    return data;
  }
}