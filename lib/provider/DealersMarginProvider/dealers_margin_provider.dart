import 'package:efuelsoft/provider/DealersMarginProvider/dealer_margin_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final sellerMarginProvider =
    StateNotifierProvider<AddExpensesNotifier, AddExpensesState>(
  (ref) => AddExpensesNotifier(),
);
