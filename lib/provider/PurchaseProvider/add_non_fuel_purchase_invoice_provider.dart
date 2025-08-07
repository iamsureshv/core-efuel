import 'package:efuelsoft/Screens/admin/purchase/non_fuel_purchase_invoice_model.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_non_fuel_parchase_invocie_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final invoiceFormProvider =
    StateNotifierProvider<InvoiceFormNotifier, InvoiceFormState>(
  (ref) => InvoiceFormNotifier(),
);
