class CompetitorPerformanceListModel {
  String? status;
  String? message;
  List<CompetitorPerformanceList>? competitorPerformanceList;

  CompetitorPerformanceListModel(
      {this.status, this.message, this.competitorPerformanceList});

  CompetitorPerformanceListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['Competitor_performance_list'] != null) {
      competitorPerformanceList = <CompetitorPerformanceList>[];
      json['Competitor_performance_list'].forEach((v) {
        competitorPerformanceList!
            .add(new CompetitorPerformanceList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.competitorPerformanceList != null) {
      data['Competitor_performance_list'] =
          this.competitorPerformanceList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CompetitorPerformanceList {
  String? fuelType;
  double? totalPurchaseVolumeOfCompetitorOne;
  double? totalPurchaseVolumeOfCompetitorTwo;
  String? month;

  CompetitorPerformanceList(
      {this.fuelType,
      this.totalPurchaseVolumeOfCompetitorOne,
      this.totalPurchaseVolumeOfCompetitorTwo,
      this.month});

  CompetitorPerformanceList.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    totalPurchaseVolumeOfCompetitorOne =
        json['totalPurchaseVolumeOfCompetitorOne'];
    totalPurchaseVolumeOfCompetitorTwo =
        json['totalPurchaseVolumeOfCompetitorTwo'];
    month = json['month'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    data['totalPurchaseVolumeOfCompetitorOne'] =
        this.totalPurchaseVolumeOfCompetitorOne;
    data['totalPurchaseVolumeOfCompetitorTwo'] =
        this.totalPurchaseVolumeOfCompetitorTwo;
    data['month'] = this.month;
    return data;
  }
}