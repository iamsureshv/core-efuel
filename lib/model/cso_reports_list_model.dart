class CSOReportsListModel {
  final List<String> months;

  CSOReportsListModel({required this.months});

  factory CSOReportsListModel.fromJson(List<dynamic> json) {
    return CSOReportsListModel(
      months: json.map((e) => e.toString()).toList(),
    );
  }

  List<dynamic> toJson() {
    return months;
  }
}
