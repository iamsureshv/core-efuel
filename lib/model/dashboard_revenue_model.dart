class DashboardRevenueModel {
  Revenue? revenue;
  String? status;
  String? message;

  DashboardRevenueModel({this.revenue, this.status, this.message});

  DashboardRevenueModel.fromJson(Map<String, dynamic> json) {
    revenue =
        json['revenue'] != null ? new Revenue.fromJson(json['revenue']) : null;
    status = json['status'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.revenue != null) {
      data['revenue'] = this.revenue!.toJson();
    }
    data['status'] = this.status;
    data['message'] = this.message;
    return data;
  }
}

class Revenue {
  Week? week;
  Month? month;
  Today? today;
  double? todayOpeningBalance;

  Revenue({this.week, this.month, this.today, this.todayOpeningBalance});

  Revenue.fromJson(Map<String, dynamic> json) {
    week = json['week'] != null ? new Week.fromJson(json['week']) : null;
    month = json['month'] != null ? new Month.fromJson(json['month']) : null;
    today = json['today'] != null ? new Today.fromJson(json['today']) : null;
    todayOpeningBalance = json['todayOpeningBalance'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.week != null) {
      data['week'] = this.week!.toJson();
    }
    if (this.month != null) {
      data['month'] = this.month!.toJson();
    }
    if (this.today != null) {
      data['today'] = this.today!.toJson();
    }
    data['todayOpeningBalance'] = this.todayOpeningBalance;
    return data;
  }
}

class Week {
  double? totalVolume;
  double? totalRevenue;

  Week({this.totalVolume, this.totalRevenue});

  Week.fromJson(Map<String, dynamic> json) {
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

class Month {
  double? totalVolume;
  double? totalRevenue;

  Month({this.totalVolume, this.totalRevenue});

  Month.fromJson(Map<String, dynamic> json) {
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
