import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/Screens/admin/purchase/purchase_invoice_model.dart';

// class InvoiceNotifier extends StateNotifier<InvoiceModel> {
//   InvoiceNotifier()
//       : super(InvoiceModel(
//           id: 0,
//           vendorName: '',
//           invoiceDate: '',
//           deliveryDate: '',
//           invoiceNo: '',
//           roundOff: '',
//           invoiceAmount: 0.0,
//         ));

//   void setId(int id) {
//     state = state.copyWith(id: id);
//   }

//   void setVendorName(String name) {
//     final error = name.trim().isEmpty ? "Vendor name is required" : null;
//     state = state.copyWith(vendorName: name, vendorNameError: error);
//   }

//   void setInvoiceDate(String date) {
//     final error = date.trim().isEmpty ? "Invoice date is required" : null;
//     state = state.copyWith(invoiceDate: date, invoiceDateError: error);
//   }

//   void setDeliveryDate(String date) {
//     final error = date.trim().isEmpty ? "Delivery date is required" : null;
//     state = state.copyWith(deliveryDate: date, deliveryDateError: error);
//   }

//   void setAmount(String amountStr) {
//     final parsed = double.tryParse(amountStr);
//     final error = parsed == null ? "Amount is invalid" : null;

//     state = state.copyWith(
//       invoiceAmount: parsed ?? state.invoiceAmount,
//       invoiceAmountError: error,
//     );
//   }

//   void setInvoiceNo(String number) {
//     final error = number.trim().isEmpty ? "Invoice number is required" : null;
//     state = state.copyWith(invoiceNo: number, invoiceNumberError: error);
//   }

//   void setRoundOff(String value) {
//     String? error;
//     if (value.trim().isEmpty) {
//       error = "Round Off is required";
//     } else if (double.tryParse(value) == null) {
//       error = "Enter a valid number";
//     }

//     state = state.copyWith(roundOff: value, roundOffError: error);
//   }

//   bool validate(String vendorName, String invoiceNo, String roundOff) {
//     setVendorName(vendorName);
//     setInvoiceNo(invoiceNo);
//     setRoundOff(roundOff);

//     return state.vendorNameError == null &&
//         state.invoiceNumberError == null &&
//         state.roundOffError == null;
//   }
// }

class InvoiceNotifier extends StateNotifier<InvoiceModel> {
  InvoiceNotifier()
      : super(InvoiceModel(
          id: 0,
          vendorName: '',
          invoiceDate: '',
          deliveryDate: '',
          invoiceNo: '',
          roundOff: '',
          invoiceAmount: 0.0,
        ));

  void setId(int id) {
    state = state.copyWith(id: id);
  }

  void setVendorName(String name) {
    final error = name.trim().isEmpty ? "Vendor name is required" : null;
    state = state.copyWith(vendorName: name, vendorNameError: error);
  }

  void setInvoiceDate(String date) {
    final error = date.trim().isEmpty ? "Invoice date is required" : null;
    state = state.copyWith(invoiceDate: date, invoiceDateError: error);
  }

  void setDeliveryDate(String date) {
    state = state.copyWith(deliveryDate: date, deliveryDateError: null);
  }

  void setAmount(String amountStr) {
    final parsed = double.tryParse(amountStr);
    final error = parsed == null ? "Invoice amount is invalid" : null;

    state = state.copyWith(
      invoiceAmount: parsed ?? state.invoiceAmount,
      invoiceAmountError: error,
    );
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

  bool validateAll({
    required String vendorName,
    required String invoiceDate,
    required String deliveryDate,
    required String invoiceNo,
    required String roundOff,
    required String invoiceAmount,
  }) {
    setVendorName(vendorName);
    setInvoiceDate(invoiceDate);
    setDeliveryDate(deliveryDate);
    setInvoiceNo(invoiceNo);
    setRoundOff(roundOff);
    setAmount(invoiceAmount);

    return state.vendorNameError == null &&
        state.invoiceNumberError == null &&
        state.invoiceDateError == null &&
        state.deliveryDateError == null &&
        state.roundOffError == null &&
        state.invoiceAmountError == null;
  }
}

