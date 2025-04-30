import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_notifier.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final addExpensesProvider = ChangeNotifierProvider((ref) => AddExpensesState());
