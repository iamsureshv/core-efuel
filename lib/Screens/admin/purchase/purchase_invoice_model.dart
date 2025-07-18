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

  InvoiceModel({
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

  InvoiceModel copyWith({
    int? id,
    String? vendorName,
    String? invoiceDate,
    String? deliveryDate,
    String? invoiceNo,
    String? roundOff,
    double? invoiceAmount,
    String? vendorNameError,
    String? invoiceNumberError,
    String? roundOffError,
    String? invoiceAmountError,
    String? invoiceDateError,
    String? deliveryDateError,
  }) {
    return InvoiceModel(
      id: id ?? this.id,
      vendorName: vendorName ?? this.vendorName,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      invoiceNo: invoiceNo ?? this.invoiceNo,
      roundOff: roundOff ?? this.roundOff,
      invoiceAmount: invoiceAmount ?? this.invoiceAmount,
      vendorNameError: vendorNameError ?? this.vendorNameError,
      invoiceNumberError: invoiceNumberError ?? this.invoiceNumberError,
      roundOffError: roundOffError ?? this.roundOffError,
      invoiceAmountError: invoiceAmountError ?? this.invoiceAmountError,
      deliveryDateError: deliveryDateError ?? this.deliveryDateError,
      invoiceDateError: invoiceDateError ?? this.invoiceDateError,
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



// // invoice_model.dart
// class InvoiceModel {
//   final int id;
//   final String vendorName;
//   final String invoiceDate;
//   final String deliveryDate;
//   final String invoiceNo;
//   final String roundOff;
//   final double invoiceAmount;

//   // Add validation fields
//   final String? vendorNameError;
//   final String? invoiceNumberError;
//   final String? roundOffError;
//   final String? invoiceDateError;
//   final String? deliveryDateError;
//   final String? invoiceAmountError;

//   InvoiceModel(
//       {required this.id,
//       required this.vendorName,
//       required this.invoiceDate,
//       required this.deliveryDate,
//       required this.invoiceNo,
//       required this.roundOff,
//       required this.invoiceAmount,
//       this.vendorNameError,
//       this.invoiceNumberError,
//       this.roundOffError,
//       this.invoiceAmountError,
//       this.invoiceDateError,
//       this.deliveryDateError});

//   InvoiceModel copyWith({
//     int? id,
//     String? vendorName,
//     String? invoiceDate,
//     String? deliveryDate,
//     String? invoiceNo,
//     String? roundOff,
//     double? invoiceAmount,
//     String? vendorNameError,
//     String? invoiceNumberError,
//     String? roundOffError,
//     String? invoiceAmountError,
//     String? deliveryDateError,
//     String? invoiceDateError,
//   }) {
//     return InvoiceModel(
//       id: id ?? this.id,
//       vendorName: vendorName ?? this.vendorName,
//       invoiceDate: invoiceDate ?? this.invoiceDate,
//       deliveryDate: deliveryDate ?? this.deliveryDate,
//       invoiceNo: invoiceNo ?? this.invoiceNo,
//       roundOff: roundOff ?? this.roundOff,
//       // invoiceAmount: invoiceAmount ?? this.invoiceAmount,
//       invoiceAmount: invoiceAmount ?? this.invoiceAmount,

//       vendorNameError: vendorNameError,
//       invoiceNumberError: invoiceNumberError,
//       roundOffError: roundOffError,
//       invoiceAmountError: invoiceAmountError,
//       deliveryDateError: deliveryDateError,
//       invoiceDateError: invoiceDateError,
//     );
//   }

//   Map<String, dynamic> toUpdateJson() {
//     return {
//       'purchaseId': id,
//       'vendorName': vendorName,
//       'invoiceDate': invoiceDate,
//       'deliveryDate': deliveryDate,
//       'invoiceNo': invoiceNo,
//       'roundOff': roundOff,
//       'invoiceAmount': invoiceAmount,
//     };
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'vendorName': vendorName,
//       'invoiceDate': invoiceDate,
//       'deliveryDate': deliveryDate,
//       'invoiceNo': invoiceNo,
//       'roundOff': roundOff,
//       'invoiceAmount': invoiceAmount
//     };
//   }
// }
