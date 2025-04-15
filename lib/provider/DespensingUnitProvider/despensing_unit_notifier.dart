import 'package:efuelsoft/Screens/admin/dispensing_unit/add_despensing_unit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DispensingUnitFormState {
  final List<NozzleInput> nozzleInputs;
  final bool isValid;

  DispensingUnitFormState({
    required this.nozzleInputs,
    this.isValid = false,
  });

  DispensingUnitFormState copyWith({
    List<NozzleInput>? nozzleInputs,
    bool? isValid,
  }) {
    return DispensingUnitFormState(
      nozzleInputs: nozzleInputs ?? this.nozzleInputs,
      isValid: isValid ?? this.isValid,
    );
  }
}

class DispensingUnitFormNotifier
    extends StateNotifier<DispensingUnitFormState> {
  DispensingUnitFormNotifier()
      : super(DispensingUnitFormState(nozzleInputs: [NozzleInput()]));

  void updateNozzleInput(int index, String? number, String? fuelType) {
    final updatedList = [...state.nozzleInputs];
    if (index < updatedList.length) {
      updatedList[index].nozzleNumberController.text = number ?? '';
      updatedList[index].fuelType = fuelType;
      state = state.copyWith(nozzleInputs: updatedList);
    }
  }

  void addNozzleInput() {
    state =
        state.copyWith(nozzleInputs: [...state.nozzleInputs, NozzleInput()]);
  }

  void removeNozzleInput(int index) {
    final updatedList = [...state.nozzleInputs]..removeAt(index);
    state = state.copyWith(nozzleInputs: updatedList);
  }

  bool validateForm() {
    bool isValid = true;

    for (var nozzle in state.nozzleInputs) {
      if (nozzle.nozzleNumberController.text.trim().isEmpty ||
          (nozzle.fuelType == null)) {
        isValid = false;
        break;
      }
    }

    state = state.copyWith(isValid: isValid);
    return isValid;
  }

  List<NozzleInput> get nozzleInputs => state.nozzleInputs;
}
