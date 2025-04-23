// invoice_form_state.dart

class InvoiceFormState {
  final String? purchaseId;
  final String vendorName;
  final String invoiceDate;
  final String deliveryDate;
  final String invoiceNo;
  final String grossAmount;
  final String schemeDiscount;
  final String taxableAmount;
  final String cgst;
  final String sgst;
  final String netTotal;
  final String roundOff;
  final String invoiceAmount;
  final String? vendorNameError;
  final String? invoiceNoError;
  final String? grossAmountError;
  final String? schemeDiscountError;
  final String? taxableAmountError;
  final String? cgstError;
  final String? sgstError;
  final String? netTotalError;
  final String? roundOffError;
  final String? invoiceAmountError;

  const InvoiceFormState({
    this.purchaseId = '',
    this.vendorName = '',
    this.invoiceDate = '',
    this.deliveryDate = '',
    this.invoiceNo = '',
    this.grossAmount = '',
    this.schemeDiscount = '',
    this.taxableAmount = '',
    this.cgst = '',
    this.sgst = '',
    this.netTotal = '',
    this.roundOff = '',
    this.invoiceAmount = '',
    this.vendorNameError,
    this.invoiceNoError,
    this.grossAmountError,
    this.schemeDiscountError,
    this.taxableAmountError,
    this.cgstError,
    this.sgstError,
    this.netTotalError,
    this.roundOffError,
    this.invoiceAmountError,
  });

  InvoiceFormState copyWith({
    String? purchaseId,
    String? vendorName,
    String? invoiceDate,
    String? deliveryDate,
    String? invoiceNo,
    String? grossAmount,
    String? schemeDiscount,
    String? taxableAmount,
    String? cgst,
    String? sgst,
    String? netTotal,
    String? roundOff,
    String? invoiceAmount,
    String? vendorNameError,
    String? invoiceNoError,
    String? grossAmountError,
    String? schemeDiscountError,
    String? taxableAmountError,
    String? cgstError,
    String? sgstError,
    String? netTotalError,
    String? roundOffError,
    String? invoiceAmountError,
  }) {
    return InvoiceFormState(
      purchaseId: purchaseId ?? this.purchaseId,
      vendorName: vendorName ?? this.vendorName,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      invoiceNo: invoiceNo ?? this.invoiceNo,
      grossAmount: grossAmount ?? this.grossAmount,
      schemeDiscount: schemeDiscount ?? this.schemeDiscount,
      taxableAmount: taxableAmount ?? this.taxableAmount,
      cgst: cgst ?? this.cgst,
      sgst: sgst ?? this.sgst,
      netTotal: netTotal ?? this.netTotal,
      roundOff: roundOff ?? this.roundOff,
      invoiceAmount: invoiceAmount ?? this.invoiceAmount,
      vendorNameError: vendorNameError,
      invoiceNoError: invoiceNoError,
      grossAmountError: grossAmountError,
      schemeDiscountError: schemeDiscountError,
      taxableAmountError: taxableAmountError,
      cgstError: cgstError,
      sgstError: sgstError,
      netTotalError: netTotalError,
      roundOffError: roundOffError,
      invoiceAmountError: invoiceAmountError,
    );
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'purchaseId': purchaseId,
      'vendorName': vendorName,
      'invoiceDate': invoiceDate,
      'deliveryDate': deliveryDate,
      'invoiceNo': invoiceNo,
      'grossAmount': grossAmount,
      'schemaDiscount': schemeDiscount,
      'taxableAmount': taxableAmount,
      'cgst': cgst,
      'sgst': sgst,
      'netTotal': netTotal,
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
      'grossAmount': grossAmount,
      'schemaDiscount': schemeDiscount,
      'taxableAmount': taxableAmount,
      'cgst': cgst,
      'sgst': sgst,
      'netTotal': netTotal,
      'roundOff': roundOff,
      'invoiceAmount': invoiceAmount,
    };
  }
}
