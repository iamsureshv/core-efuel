class GetEditableCompetatiorModel {
  String? status;
  String? message;
  List<CompetitorFuelPurchase>? competitorFuelPurchase;

  GetEditableCompetatiorModel(
      {this.status, this.message, this.competitorFuelPurchase});

  GetEditableCompetatiorModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['Competitor_fuel_purchase'] != null) {
      competitorFuelPurchase = <CompetitorFuelPurchase>[];
      json['Competitor_fuel_purchase'].forEach((v) {
        competitorFuelPurchase!.add(new CompetitorFuelPurchase.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.competitorFuelPurchase != null) {
      data['Competitor_fuel_purchase'] =
          this.competitorFuelPurchase!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CompetitorFuelPurchase {
  int? id;
  String? competitorName;
  String? month;
  String? fuel;
  String? totalPurchaseVolume;
  int? petrolPumpId;
  String? date;
  String? createdTime;
  String? updatedTime;

  CompetitorFuelPurchase(
      {this.id,
      this.competitorName,
      this.month,
      this.fuel,
      this.totalPurchaseVolume,
      this.petrolPumpId,
      this.date,
      this.createdTime,
      this.updatedTime});

  CompetitorFuelPurchase.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    competitorName = json['competitorName'];
    month = json['month'];
    fuel = json['fuel'];
    totalPurchaseVolume = json['totalPurchaseVolume'];
    petrolPumpId = json['petrolPumpId'];
    date = json['date'];
    createdTime = json['createdTime'];
    updatedTime = json['updatedTime'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['competitorName'] = this.competitorName;
    data['month'] = this.month;
    data['fuel'] = this.fuel;
    data['totalPurchaseVolume'] = this.totalPurchaseVolume;
    data['petrolPumpId'] = this.petrolPumpId;
    data['date'] = this.date;
    data['createdTime'] = this.createdTime;
    data['updatedTime'] = this.updatedTime;
    return data;
  }
}