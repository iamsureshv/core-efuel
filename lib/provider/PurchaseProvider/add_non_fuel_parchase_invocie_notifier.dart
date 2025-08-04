import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/Screens/admin/purchase/non_fuel_purchase_invoice_model.dart';

class InvoiceFormNotifier extends StateNotifier<InvoiceFormState> {
  InvoiceFormNotifier() : super(const InvoiceFormState());

  void setVendorName(String value) {
    final error = value.trim().isEmpty ? "Vendor name is required" : null;
    state = state.copyWith(vendorName: value, vendorNameError: error);
  }

  void setInvoiceNo(String value) {
    final error = value.trim().isEmpty ? "Invoice number is required" : null;
    state = state.copyWith(invoiceNo: value, invoiceNoError: error);
  }

  void setGrossAmount(String value) {
    final error = value.trim().isEmpty
        ? "Gross amount is required"
        : double.tryParse(value) == null
            ? "Enter valid amount"
            : null;
    state = state.copyWith(grossAmount: value, grossAmountError: error);
  }

  void setSchemeDiscount(String value) {
    final parsedDiscount = double.tryParse(value);
    String? error;

    if (value.trim().isNotEmpty && parsedDiscount == null) {
      error = "Enter valid discount";
    } else {
      final grossAmount = double.tryParse(state.grossAmount ?? '');
      if (grossAmount != null &&
          parsedDiscount != null &&
          parsedDiscount > grossAmount) {
        error = "Cannot exceed gross amount";
      }
    }

    state = state.copyWith(
      schemeDiscount: value,
      schemeDiscountError: error,
    );
  }

//   void setSchemeDiscount(String value) {
//     final error = value.trim().isNotEmpty && double.tryParse(value) == null
//         ? "Enter valid discount"
//         : null;
//         if (schemeDiscount > grossAmount) {
//   invoiceNotifier.setSchemeDiscountError("Cannot exceed gross amount");
// }
//     state = state.copyWith(schemeDiscount: value, schemeDiscountError: error);
//   }

  void setTaxableAmount(String value) {
    final error = value.trim().isEmpty
        ? "Taxable amount is required"
        : double.tryParse(value) == null
            ? "Enter valid amount"
            : null;
    state = state.copyWith(taxableAmount: value, taxableAmountError: error);
  }

  void setCgst(String value) {
    final error = value.trim().isNotEmpty && double.tryParse(value) == null
        ? "Enter valid CGST"
        : null;
    state = state.copyWith(cgst: value, cgstError: error);
  }

  void setSgst(String value) {
    final error = value.trim().isNotEmpty && double.tryParse(value) == null
        ? "Enter valid SGST"
        : null;
    state = state.copyWith(sgst: value, sgstError: error);
  }

  void setNetTotal(String value) {
    final error = value.trim().isEmpty
        ? "Net total is required"
        : double.tryParse(value) == null
            ? "Enter valid amount"
            : null;
    state = state.copyWith(netTotal: value, netTotalError: error);
  }

  void setRoundOff(String value) {
    final error = value.trim().isNotEmpty && double.tryParse(value) == null
        ? "Enter valid round off"
        : null;
    state = state.copyWith(roundOff: value, roundOffError: error);
  }

  void setInvoiceAmount(String value) {
    final error = value.trim().isEmpty
        ? "Invoice amount is required"
        : double.tryParse(value) == null
            ? "Enter valid amount"
            : null;
    state = state.copyWith(invoiceAmount: value, invoiceAmountError: error);
  }

  // Optional date fields - no error checks for now
  void setInvoiceDate(String value) {
    state = state.copyWith(invoiceDate: value);
  }

  void setDeliveryDate(String value) {
    state = state.copyWith(deliveryDate: value);
  }

  void setPurchaseId(String value) {
    state = state.copyWith(purchaseId: value);
  }

  // ✅ Main form validation trigger
  bool validateAllFields() {
    setVendorName(state.vendorName);
    setInvoiceNo(state.invoiceNo);
    setGrossAmount(state.grossAmount);
    setSchemeDiscount(state.schemeDiscount);
    setTaxableAmount(state.taxableAmount);
    setCgst(state.cgst);
    setSgst(state.sgst);
    setNetTotal(state.netTotal);
    setRoundOff(state.roundOff);
    setInvoiceAmount(state.invoiceAmount);

    return state.vendorNameError == null &&
        state.invoiceNoError == null &&
        state.grossAmountError == null &&
        state.schemeDiscountError == null &&
        state.taxableAmountError == null &&
        state.cgstError == null &&
        state.sgstError == null &&
        state.netTotalError == null &&
        state.roundOffError == null &&
        state.invoiceAmountError == null;
  }
}



// // invoice_notifier.dart

// import 'package:efuelsoft/Screens/admin/purchase/non_fuel_purchase_invoice_model.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class InvoiceFormNotifier extends StateNotifier<InvoiceFormState> {
//   InvoiceFormNotifier()
//       : super(const InvoiceFormState(
//           purchaseId: '',
//           vendorName: '',
//           invoiceDate: '',
//           deliveryDate: '',
//           invoiceNo: '',
//           grossAmount: '',
//           schemeDiscount: '',
//           taxableAmount: '',
//           cgst: '',
//           sgst: '',
//           netTotal: '',
//           roundOff: '',
//           invoiceAmount: '',
//         ));

//   void setPurchaseId(String value) {
//     state = state.copyWith(purchaseId: value);
//   }

//   void setVendorName(String value) {
//     state = state.copyWith(vendorName: value);
//   }

//   void setInvoiceDate(String value) {
//     state = state.copyWith(invoiceDate: value);
//   }

//   void setDeliveryDate(String value) {
//     state = state.copyWith(deliveryDate: value);
//   }

//   void setInvoiceNo(String value) {
//     state = state.copyWith(invoiceNo: value);
//   }

//   void setGrossAmount(String value) {
//     state = state.copyWith(grossAmount: value);
//   }

//   void setSchemeDiscount(String value) {
//     state = state.copyWith(schemeDiscount: value);
//   }

//   void setTaxableAmount(String value) {
//     state = state.copyWith(taxableAmount: value);
//   }

//   void setCgst(String value) {
//     state = state.copyWith(cgst: value);
//   }

//   void setSgst(String value) {
//     state = state.copyWith(sgst: value);
//   }

//   void setNetTotal(String value) {
//     state = state.copyWith(netTotal: value);
//   }

//   void setRoundOff(String value) {
//     state = state.copyWith(roundOff: value);
//   }

//   void setInvoiceAmount(String value) {
//     state = state.copyWith(invoiceAmount: value);
//   }
// }
