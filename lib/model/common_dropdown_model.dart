class DropdownData {
  final List<String> fillType;
  final List<String> fuelType;
  final List<String> status;
  final List<String> productType;
  final List<String> productName;
  final List<String> productCategory;
  final List<String> paymentType;
  final List<String> upiPayment;
  final List<String> creditUpiPayment;
  final List<String> brand;

  DropdownData({
    required this.fillType,
    required this.fuelType,
    required this.status,
    required this.productType,
    required this.productName,
    required this.productCategory,
    required this.paymentType,
    required this.upiPayment,
    required this.creditUpiPayment,
    required this.brand,
  });

  factory DropdownData.fromJson(Map<String, dynamic> json) {
    return DropdownData(
      fillType: json['fill_type']
              ?.toString()
              .split(',')
              .map((e) => e.trim())
              .toList() ??
          [],
      fuelType: json['fuel_type']
              ?.toString()
              .split(',')
              .map((e) => e.trim())
              .toList() ??
          [],
      status:
          json['status']?.toString().split(',').map((e) => e.trim()).toList() ??
              [],
      productType: json['product_type']
              ?.toString()
              .split(',')
              .map((e) => e.trim())
              .toList() ??
          [],
      productName: json['product_name']
              ?.toString()
              .split(',')
              .map((e) => e.trim())
              .toList() ??
          [],
      productCategory: json['product_category']
              ?.toString()
              .split(',')
              .map((e) => e.trim())
              .toList() ??
          [],
      paymentType: json['payment_type']
              ?.toString()
              .split(',')
              .map((e) => e.trim())
              .toList() ??
          [],
      upiPayment: json['upi_payment']
              ?.toString()
              .split(',')
              .map((e) => e.trim())
              .toList() ??
          [],
      creditUpiPayment: json['credit_payment_type']
              ?.toString()
              .split(',')
              .map((e) => e.trim())
              .toList() ??
          [],
      brand:
          json['brand']?.toString().split(',').map((e) => e.trim()).toList() ??
              [],
    );
  }

  DropdownData copyWith({
    List<String>? fillType,
    List<String>? fuelType,
    List<String>? status,
    List<String>? productType,
    List<String>? productName,
    List<String>? productCategory,
    List<String>? paymentType,
    List<String>? upiPayment,
    List<String>? creditUpiPayment,
    List<String>? brand,
  }) {
    return DropdownData(
      fillType: fillType ?? this.fillType,
      fuelType: fuelType ?? this.fuelType,
      status: status ?? this.status,
      productType: productType ?? this.productType,
      productName: productName ?? this.productName,
      productCategory: productCategory ?? this.productCategory,
      paymentType: paymentType ?? this.paymentType,
      upiPayment: upiPayment ?? this.upiPayment,
      creditUpiPayment: creditUpiPayment ?? this.creditUpiPayment,
      brand: brand ?? this.brand,
    );
  }
}
