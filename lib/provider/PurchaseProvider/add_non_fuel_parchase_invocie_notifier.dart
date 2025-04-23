// invoice_notifier.dart

import 'package:efuelsoft/Screens/admin/purchase/non_fuel_purchase_invoice_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InvoiceFormNotifier extends StateNotifier<InvoiceFormState> {
  InvoiceFormNotifier()
      : super(const InvoiceFormState(
          purchaseId: '',
          vendorName: '',
          invoiceDate: '',
          deliveryDate: '',
          invoiceNo: '',
          grossAmount: '',
          schemeDiscount: '',
          taxableAmount: '',
          cgst: '',
          sgst: '',
          netTotal: '',
          roundOff: '',
          invoiceAmount: '',
        ));

  void setPurchaseId(String value) {
    state = state.copyWith(purchaseId: value);
  }

  void setVendorName(String value) {
    state = state.copyWith(vendorName: value);
  }

  void setInvoiceDate(String value) {
    state = state.copyWith(invoiceDate: value);
  }

  void setDeliveryDate(String value) {
    state = state.copyWith(deliveryDate: value);
  }

  void setInvoiceNo(String value) {
    state = state.copyWith(invoiceNo: value);
  }

  void setGrossAmount(String value) {
    state = state.copyWith(grossAmount: value);
  }

  void setSchemeDiscount(String value) {
    state = state.copyWith(schemeDiscount: value);
  }

  void setTaxableAmount(String value) {
    state = state.copyWith(taxableAmount: value);
  }

  void setCgst(String value) {
    state = state.copyWith(cgst: value);
  }

  void setSgst(String value) {
    state = state.copyWith(sgst: value);
  }

  void setNetTotal(String value) {
    state = state.copyWith(netTotal: value);
  }

  void setRoundOff(String value) {
    state = state.copyWith(roundOff: value);
  }

  void setInvoiceAmount(String value) {
    state = state.copyWith(invoiceAmount: value);
  }
}
