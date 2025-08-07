class CompetitorListModel {
  String? message;
  String? status;
  List<String>? competitorList;

  CompetitorListModel({this.message, this.status, this.competitorList});

  CompetitorListModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    status = json['status'];
    competitorList = json['Competitor_list'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    data['status'] = this.status;
    data['Competitor_list'] = this.competitorList;
    return data;
  }
}