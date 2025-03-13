class DropdownData {
  final List<String> fillType;
  final List<String> fuelType;
  final List<String> status;

  DropdownData({
    required this.fillType,
    required this.fuelType,
    required this.status,
  });

  factory DropdownData.fromJson(Map<String, dynamic> json) {
    return DropdownData(
      fillType: json['fill_type'].toString().split(',').map((e) => e.trim()).toList(),
      fuelType: json['fuel_type'].toString().split(',').map((e) => e.trim()).toList(),
      status: json['status'].toString().split(',').map((e) => e.trim()).toList(),
    );
  }
}
