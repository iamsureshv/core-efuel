class DensityList {
  /// A dynamic map of month name (e.g. "APRIL 2025") to a list of density entries
  Map<String, List<DensityEntry>> dataByMonth = {};

  DensityList();

  /// Factory constructor to create a DensityList from JSON
  factory DensityList.fromJson(Map<String, dynamic> json) {
    final list = DensityList();
    json.forEach((month, entries) {
      if (entries is List) {
        list.dataByMonth[month] =
            entries.map((e) => DensityEntry.fromJson(e)).toList();
      }
    });
    return list;
  }

  /// Convert back to JSON
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    dataByMonth.forEach((month, entries) {
      json[month] = entries.map((e) => e.toJson()).toList();
    });
    return json;
  }

  /// Optional: Get all month keys
  List<String> getMonths() => dataByMonth.keys.toList();

  /// Optional: Get entries for a specific month
  List<DensityEntry>? getEntries(String month) => dataByMonth[month];
}

class DensityEntry {
  final String? date;
  final String? user;
  final String? status;

  DensityEntry({this.date, this.user, this.status});

  factory DensityEntry.fromJson(Map<String, dynamic> json) {
    return DensityEntry(
      date: json["date"],
      user: json["user"],
      status: json["status"],
    );
  }

  Map<String, dynamic> toJson() => {
        "date": date,
        "user": user,
        "status": status,
      };
}
