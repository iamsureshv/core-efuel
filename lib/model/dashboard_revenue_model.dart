class DashboardRevenueModel {
  Revenue? revenue;
  String? message;
  String? status;

  DashboardRevenueModel({this.revenue, this.message, this.status});

  DashboardRevenueModel.fromJson(Map<String, dynamic> json) {
    revenue =
        json['revenue'] != null ? new Revenue.fromJson(json['revenue']) : null;
    message = json['message'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.revenue != null) {
      data['revenue'] = this.revenue!.toJson();
    }
    data['message'] = this.message;
    data['status'] = this.status;
    return data;
  }
}

class Revenue {
  Today? today;
  Today? week;
  Today? month;

  Revenue({this.today, this.week, this.month});

  Revenue.fromJson(Map<String, dynamic> json) {
    today = json['today'] != null ? new Today.fromJson(json['today']) : null;
    week = json['week'] != null ? new Today.fromJson(json['week']) : null;
    month = json['month'] != null ? new Today.fromJson(json['month']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.today != null) {
      data['today'] = this.today!.toJson();
    }
    if (this.week != null) {
      data['week'] = this.week!.toJson();
    }
    if (this.month != null) {
      data['month'] = this.month!.toJson();
    }
    return data;
  }
}

class Today {
  double? totalVolume;
  double? totalRevenue;

  Today({this.totalVolume, this.totalRevenue});

  Today.fromJson(Map<String, dynamic> json) {
    totalVolume = json['total_volume'];
    totalRevenue = json['total_revenue'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total_volume'] = this.totalVolume;
    data['total_revenue'] = this.totalRevenue;
    return data;
  }
}
