import 'package:efuelsoft/Screens/admin/purchase/purchase_invoice_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InvoiceNotifier extends StateNotifier<InvoiceModel> {
  InvoiceNotifier()
      : super(InvoiceModel(
          id: 0,
          vendorName: '',
          invoiceDate: '',
          deliveryDate: '',
          invoiceNo: '',
          roundOff: '',
        ));

  void setId(int id) {
    state = state.copyWith(id: id);
  }

  void setVendorName(String name) {
    final error = name.trim().isEmpty ? "Vendor name is required" : null;
    state = state.copyWith(vendorName: name, vendorNameError: error);
  }

  void setInvoiceDate(String date) {
    state = state.copyWith(invoiceDate: date);
  }

  void setDeliveryDate(String date) {
    state = state.copyWith(deliveryDate: date);
  }

  void setInvoiceNo(String number) {
    final error = number.trim().isEmpty ? "Invoice number is required" : null;
    state = state.copyWith(invoiceNo: number, invoiceNumberError: error);
  }

  void setRoundOff(String value) {
    String? error;
    if (value.trim().isEmpty) {
      error = "Round Off is required";
    } else if (double.tryParse(value) == null) {
      error = "Enter a valid number";
    }

    state = state.copyWith(roundOff: value, roundOffError: error);
  }

  bool validate(String vendorName, String invoiceNo, String roundOff) {
    setVendorName(vendorName);
    setInvoiceNo(invoiceNo);
    setRoundOff(roundOff);

    return state.vendorNameError == null &&
        state.invoiceNumberError == null &&
        state.roundOffError == null;
  }
}
