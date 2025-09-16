class InvoiceModel {
  final int id;
  final String vendorName;
  final String invoiceDate;
  final String deliveryDate;
  final String invoiceNo;
  final String roundOff;
  final double invoiceAmount;

  // Validation fields
  final String? vendorNameError;
  final String? invoiceNumberError;
  final String? roundOffError;
  final String? invoiceDateError;
  final String? deliveryDateError;
  final String? invoiceAmountError;

  const InvoiceModel({
    required this.id,
    required this.vendorName,
    required this.invoiceDate,
    required this.deliveryDate,
    required this.invoiceNo,
    required this.roundOff,
    required this.invoiceAmount,
    this.vendorNameError,
    this.invoiceNumberError,
    this.roundOffError,
    this.invoiceAmountError,
    this.invoiceDateError,
    this.deliveryDateError,
  });

  static const _noValue = Object();

  InvoiceModel copyWith({
    int? id,
    String? vendorName,
    String? invoiceDate,
    String? deliveryDate,
    String? invoiceNo,
    String? roundOff,
    double? invoiceAmount,
    Object? vendorNameError = _noValue,
    Object? invoiceNumberError = _noValue,
    Object? roundOffError = _noValue,
    Object? invoiceAmountError = _noValue,
    Object? invoiceDateError = _noValue,
    Object? deliveryDateError = _noValue,
  }) {
    return InvoiceModel(
      id: id ?? this.id,
      vendorName: vendorName ?? this.vendorName,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      invoiceNo: invoiceNo ?? this.invoiceNo,
      roundOff: roundOff ?? this.roundOff,
      invoiceAmount: invoiceAmount ?? this.invoiceAmount,
      vendorNameError: identical(vendorNameError, _noValue)
          ? this.vendorNameError
          : vendorNameError as String?,
      invoiceNumberError: identical(invoiceNumberError, _noValue)
          ? this.invoiceNumberError
          : invoiceNumberError as String?,
      roundOffError: identical(roundOffError, _noValue)
          ? this.roundOffError
          : roundOffError as String?,
      invoiceAmountError: identical(invoiceAmountError, _noValue)
          ? this.invoiceAmountError
          : invoiceAmountError as String?,
      invoiceDateError: identical(invoiceDateError, _noValue)
          ? this.invoiceDateError
          : invoiceDateError as String?,
      deliveryDateError: identical(deliveryDateError, _noValue)
          ? this.deliveryDateError
          : deliveryDateError as String?,
    );
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'purchaseId': id,
      'vendorName': vendorName,
      'invoiceDate': invoiceDate,
      'deliveryDate': deliveryDate,
      'invoiceNo': invoiceNo,
      'roundOff': roundOff,
      'invoiceAmount': invoiceAmount,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'vendorName': vendorName,
      'invoiceDate': invoiceDate,
      'deliveryDate': deliveryDate,
      'invoiceNo': invoiceNo,
      'roundOff': roundOff,
      'invoiceAmount': invoiceAmount,
    };
  }
}
