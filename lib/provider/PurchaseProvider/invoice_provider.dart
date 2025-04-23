// providers.dart
import 'package:efuelsoft/Screens/admin/purchase/purchase_invoice_model.dart';
import 'package:efuelsoft/provider/PurchaseProvider/invoice_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final invoiceProvider =
    StateNotifierProvider<InvoiceNotifier, InvoiceModel>((ref) {
  return InvoiceNotifier();
});
