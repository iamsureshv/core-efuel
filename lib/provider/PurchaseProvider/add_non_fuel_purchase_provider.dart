import 'package:efuelsoft/provider/PurchaseProvider/add_non_fuel_purchase_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final addNonFuelPurchaseProvider = StateNotifierProvider<
    AddNonFuelPurchaseFormNotifier, AddNonFuelPurchaseFormState>(
  (ref) => AddNonFuelPurchaseFormNotifier(),
);
