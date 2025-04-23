// invoice_model.dart
class InvoiceModel {
  final int id;
  final String vendorName;
  final String invoiceDate;
  final String deliveryDate;
  final String invoiceNo;
  final String roundOff;

  // Add validation fields
  final String? vendorNameError;
  final String? invoiceNumberError;
  final String? roundOffError;
  final String? invoiceDateError;
  final String? deliveryDateError;

  InvoiceModel(
      {required this.id,
      required this.vendorName,
      required this.invoiceDate,
      required this.deliveryDate,
      required this.invoiceNo,
      required this.roundOff,
      this.vendorNameError,
      this.invoiceNumberError,
      this.roundOffError,
      this.invoiceDateError,
      this.deliveryDateError});

  InvoiceModel copyWith({
    int? id,
    String? vendorName,
    String? invoiceDate,
    String? deliveryDate,
    String? invoiceNo,
    String? roundOff,
    String? vendorNameError,
    String? invoiceNumberError,
    String? roundOffError,
    String? deliveryDateError,
    String? invoiceDateError,
  }) {
    return InvoiceModel(
      id: id ?? this.id,
      vendorName: vendorName ?? this.vendorName,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      invoiceNo: invoiceNo ?? this.invoiceNo,
      roundOff: roundOff ?? this.roundOff,
      vendorNameError: vendorNameError,
      invoiceNumberError: invoiceNumberError,
      roundOffError: roundOffError,
      deliveryDateError: deliveryDateError,
      invoiceDateError: invoiceDateError,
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
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'vendorName': vendorName,
      'invoiceDate': invoiceDate,
      'deliveryDate': deliveryDate,
      'invoiceNo': invoiceNo,
      'roundOff': roundOff,
    };
  }
}
