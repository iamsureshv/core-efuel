import 'package:efuelsoft/provider/AddFuelAndNonFuelStockLevelProvider/fuel_and_non_fuel_stock_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fuelAndNonFuelStockProvider =
    ChangeNotifierProvider((ref) => FuelAndNonFuelStockState());
