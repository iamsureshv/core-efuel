class ViewProfitAndLossModel {
  List<ProfitLoss>? profitLoss;
  String? message;
  String? status;

  ViewProfitAndLossModel({this.profitLoss, this.message, this.status});

  ViewProfitAndLossModel.fromJson(Map<String, dynamic> json) {
    if (json['profit_loss'] != null) {
      profitLoss = <ProfitLoss>[];
      json['profit_loss'].forEach((v) {
        profitLoss!.add(new ProfitLoss.fromJson(v));
      });
    }
    message = json['message'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.profitLoss != null) {
      data['profit_loss'] = this.profitLoss!.map((v) => v.toJson()).toList();
    }
    data['message'] = this.message;
    data['status'] = this.status;
    return data;
  }
}

class ProfitLoss {
  int? id;
  String? fuelType;
  double? salesVolume;
  double? stockVolume;
  double? salesMargin;
  double? dealerMargin;
  double? expense;
  double? profitAndLoss;
  String? submitDate;

  ProfitLoss(
      {this.id,
      this.fuelType,
      this.salesVolume,
      this.stockVolume,
      this.salesMargin,
      this.dealerMargin,
      this.expense,
      this.profitAndLoss,
      this.submitDate});

  ProfitLoss.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fuelType = json['fuelType'];
    salesVolume = json['salesVolume'];
    stockVolume = json['stockVolume'];
    salesMargin = json['salesMargin'];
    dealerMargin = json['dealerMargin'];
    expense = json['expense'];
    profitAndLoss = json['profitAndLoss'];
    submitDate = json['submitDate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fuelType'] = this.fuelType;
    data['salesVolume'] = this.salesVolume;
    data['stockVolume'] = this.stockVolume;
    data['salesMargin'] = this.salesMargin;
    data['dealerMargin'] = this.dealerMargin;
    data['expense'] = this.expense;
    data['profitAndLoss'] = this.profitAndLoss;
    data['submitDate'] = this.submitDate;
    return data;
  }
}
