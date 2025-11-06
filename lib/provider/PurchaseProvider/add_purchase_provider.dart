import 'package:efuelsoft/common/app_imports.dart';

final fuelListProvider =
    StateNotifierProvider<FuelListNotifier, List<FuelEntry>>(
  (ref) => FuelListNotifier(),
);

class FuelListNotifier extends StateNotifier<List<FuelEntry>> {
  FuelListNotifier() : super([]);

  void addOrUpdate(FuelEntry entry) {
    final index = state.indexWhere((e) => e.fuelType == entry.fuelType);
    if (index != -1) {
      state = [
        ...state..[index] = entry,
      ];
    } else {
      state = [...state, entry];
    }
  }

  FuelEntry? getByFuelType(String fuelType) {
    return state.firstWhereOrNull((e) => e.fuelType == fuelType);
  }
}
