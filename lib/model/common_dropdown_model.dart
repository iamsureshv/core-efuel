class DropdownData {
  final List<String> fillType;
  final List<String> fuelType;
  final List<String> status;
  final List<String> productType;
  final List<String> productName;
  final List<String> productCategory;

  DropdownData({
    required this.fillType,
    required this.fuelType,
    required this.status,
    required this.productType,
    required this.productName,
    required this.productCategory,
  });

  factory DropdownData.fromJson(Map<String, dynamic> json) {
    return DropdownData(
      fillType:
          json['fillType'].toString().split(',').map((e) => e.trim()).toList(),
      fuelType:
          json['fuelType'].toString().split(',').map((e) => e.trim()).toList(),
      status:
          json['status'].toString().split(',').map((e) => e.trim()).toList(),
      productType: json['productType']
          .toString()
          .split(',')
          .map((e) => e.trim())
          .toList(),
      productName: json['productName']
          .toString()
          .split(',')
          .map((e) => e.trim())
          .toList(),
      productCategory: json['productCategory']
          .toString()
          .split(',')
          .map((e) => e.trim())
          .toList(),
    );
  }

  @override
  String toString() {
    return 'DropdownData(fillType: $fillType, fuelType: $fuelType, status: $status, productType: $productType, productName: $productName, productCategory: $productCategory)';
  }
}
