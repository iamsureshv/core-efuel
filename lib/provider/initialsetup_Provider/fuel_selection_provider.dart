import 'package:efuelsoft/model/fuel_selection_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fuelSelectionProvider =
    StateNotifierProvider<FuelSelectionNotifier, FuelSelectionModel>((ref) {
  return FuelSelectionNotifier();
});

class FuelSelectionNotifier extends StateNotifier<FuelSelectionModel> {
  FuelSelectionNotifier()
      : super(FuelSelectionModel(
          selectedFuelItems: [],
          customFuelOthers: [],
          selectedNonFuelItems: [],
          customNonFuelOthers: [],
        ));

  void updateFuelSelection(List<String> selected, List<String> others) {
    state = state.copyWith(
      selectedFuelItems: selected,
      customFuelOthers: others,
    );
  }

  void updateNonFuelSelection(List<String> selected, List<String> others) {
    state = state.copyWith(
      selectedNonFuelItems: selected,
      customNonFuelOthers: others,
    );
  }


  
}
