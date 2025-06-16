import 'package:efuelsoft/model/create_sales_calculation_model.dart';
import 'package:efuelsoft/provider/SalesCalculationProvider/create_sales_calculation_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final salesCalculationProvider = StateNotifierProvider<SalesCalculationNotifier,
    CreateSalesCalculationModel>(
  (ref) => SalesCalculationNotifier(),
);
