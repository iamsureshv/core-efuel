class ViewDailyComplainesModel {
  ComplianceList? complianceList;

  ViewDailyComplainesModel({this.complianceList});

  ViewDailyComplainesModel.fromJson(Map<String, dynamic> json) {
    complianceList = json['compliance_list'] != null
        ? new ComplianceList.fromJson(json['compliance_list'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.complianceList != null) {
      data['compliance_list'] = this.complianceList!.toJson();
    }
    return data;
  }
}

class ComplianceList {
  int? id;
  String? date;
  List<DailySalesReport>? dailySalesReport;
  List<DensityRegister>? densityRegister;
  DailySalesReport? toiletMaintannce;

  ComplianceList(
      {this.id,
      this.date,
      this.dailySalesReport,
      this.densityRegister,
      this.toiletMaintannce});

  ComplianceList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    date = json['date'];
    if (json['dailySalesReport'] != null) {
      dailySalesReport = <DailySalesReport>[];
      json['dailySalesReport'].forEach((v) {
        dailySalesReport!.add(new DailySalesReport.fromJson(v));
      });
    }
    if (json['densityRegister'] != null) {
      densityRegister = <DensityRegister>[];
      json['densityRegister'].forEach((v) {
        densityRegister!.add(new DensityRegister.fromJson(v));
      });
    }
    toiletMaintannce = json['toiletMaintannce'] != null
        ? new DailySalesReport.fromJson(json['toiletMaintannce'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['date'] = this.date;
    if (this.dailySalesReport != null) {
      data['dailySalesReport'] =
          this.dailySalesReport!.map((v) => v.toJson()).toList();
    }
    if (this.densityRegister != null) {
      data['densityRegister'] =
          this.densityRegister!.map((v) => v.toJson()).toList();
    }
    if (this.toiletMaintannce != null) {
      data['toiletMaintannce'] = this.toiletMaintannce!.toJson();
    }
    return data;
  }
}

class DailySalesReport {
  String? image;

  DailySalesReport({this.image});

  DailySalesReport.fromJson(Map<String, dynamic> json) {
    image = json['image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['image'] = this.image;
    return data;
  }
}

class DensityRegister {
  String? densityType;
  int? count;
  String? time;
  String? remarks;

  DensityRegister({this.densityType, this.count, this.time, this.remarks});

  DensityRegister.fromJson(Map<String, dynamic> json) {
    densityType = json['densityType'];
    count = json['count'];
    time = json['time'];
    remarks = json['remarks'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['densityType'] = this.densityType;
    data['count'] = this.count;
    data['time'] = this.time;
    data['remarks'] = this.remarks;
    return data;
  }
}
