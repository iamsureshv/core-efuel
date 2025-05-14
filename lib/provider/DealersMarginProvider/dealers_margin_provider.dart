import 'package:efuelsoft/provider/DealersMarginProvider/dealer_margin_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// final dealersMarginProvider = ChangeNotifierProvider((ref) => AddExpensesState());
final addExpensesProvider =
    StateNotifierProvider<AddExpensesNotifier, AddExpensesState>(
  (ref) => AddExpensesNotifier(),
);
