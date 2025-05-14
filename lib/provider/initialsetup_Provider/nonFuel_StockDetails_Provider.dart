import 'package:efuelsoft/model/nonfuel_stockDetails_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'non_fuel_stock_model.dart';

class NonFuelStockNotifier extends StateNotifier<List<NonFuelStockItemModel>> {
  NonFuelStockNotifier() : super([NonFuelStockItemModel()]);

  void addItem() {
    state = [...state, NonFuelStockItemModel()];
  }

  void removeItem(int index) {
    final newState = [...state]..removeAt(index);
    state = newState;
  }

  void updateItem(int index, NonFuelStockItemModel updatedItem) {
    final newState = [...state];
    newState[index] = updatedItem;
    state = newState;
  }

  void updateDate(int index, DateTime date) {
    final newState = [...state];
    newState[index].expirationDate = date;
    state = newState;
  }
}

final nonFuelStockProvider =
    StateNotifierProvider<NonFuelStockNotifier, List<NonFuelStockItemModel>>(
        (ref) => NonFuelStockNotifier());
