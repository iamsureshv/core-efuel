<<<<<<< Updated upstream
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DispensingUnitFormState {
  final String? serialNumber;
  final String? serialNumberError;
  final List<String?> nozzleNumberErrors;
  final List<String?> fuelTypeErrors;

  DispensingUnitFormState({
    this.serialNumber,
    this.serialNumberError,
    this.nozzleNumberErrors = const [],
    this.fuelTypeErrors = const [],
  });

  DispensingUnitFormState copyWith({
    String? serialNumber,
    String? serialNumberError,
    List<String?>? nozzleNumberErrors,
    List<String?>? fuelTypeErrors,
    bool overrideSerialError = false,
    bool overrideNozzleErrors = false,
    bool overrideFuelErrors = false,
  }) {
    return DispensingUnitFormState(
      serialNumber: serialNumber ?? this.serialNumber,
      serialNumberError:
          overrideSerialError ? serialNumberError : this.serialNumberError,
      nozzleNumberErrors: overrideNozzleErrors
          ? nozzleNumberErrors ?? []
          : this.nozzleNumberErrors,
      fuelTypeErrors:
          overrideFuelErrors ? fuelTypeErrors ?? [] : this.fuelTypeErrors,
=======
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
>>>>>>> Stashed changes
    );
  }
}

class DispensingUnitFormNotifier
    extends StateNotifier<DispensingUnitFormState> {
<<<<<<< Updated upstream
  DispensingUnitFormNotifier() : super(DispensingUnitFormState());

  /// Validates the form fields
  // bool validateForm({
  //   required String serialNumber,
  //   required List<TextEditingController> nozzleControllers,
  //   required List<String?> fuelTypes,
  // }) {
  //   bool isValid = true;

  //   String? serialError;
  //   if (serialNumber.trim().isEmpty) {
  //     serialError = "Serial number is required";
  //     isValid = false;
  //   }

  //   final nozzleErrors = <String?>[];
  //   final fuelErrors = <String?>[];

  //   for (int i = 0; i < nozzleControllers.length; i++) {
  //     final nozzle = nozzleControllers[i].text;
  //     final fuelType = fuelTypes[i];

  //     nozzleErrors.add(nozzle.isEmpty ? "Nozzle number required" : null);
  //     fuelErrors.add(
  //         fuelType == null || fuelType.isEmpty ? "Fuel type required" : null);

  //     if (nozzle.isEmpty || fuelType == null || fuelType.isEmpty) {
  //       isValid = false;
  //     }
  //   }

  //   state = state.copyWith(
  //     serialNumber: serialNumber,
  //     serialNumberError: serialError,
  //     nozzleNumberErrors: nozzleErrors,
  //     fuelTypeErrors: fuelErrors,
  //   );

  //   return isValid;
  // }

  bool validateForm({
    required String serialNumber,
    required List<TextEditingController> nozzleControllers,
    required List<String?> fuelTypes,
  }) {
    bool isValid = true;

    String? serialError;
    if (serialNumber.trim().isEmpty) {
      serialError = "Serial number is required";
      isValid = false;
    }

    final nozzleErrors = <String?>[];
    final fuelErrors = <String?>[];

    for (int i = 0; i < nozzleControllers.length; i++) {
      final nozzle = nozzleControllers[i].text;
      final fuelType = fuelTypes[i];

      final nozzleError = nozzle.isEmpty ? "Nozzle number required" : null;
      final fuelError =
          fuelType == null || fuelType.isEmpty ? "Fuel type required" : null;

      nozzleErrors.add(nozzleError);
      fuelErrors.add(fuelError);

      if (nozzleError != null || fuelError != null) {
        isValid = false;
      }
    }

    state = state.copyWith(
      serialNumber: serialNumber,
      serialNumberError: serialError,
      nozzleNumberErrors: nozzleErrors,
      fuelTypeErrors: fuelErrors,
      overrideSerialError: true,
      overrideNozzleErrors: true,
      overrideFuelErrors: true,
    );

    return isValid;
  }

  void updateSerialNumber(String value) {
    String? error;
    if (value.trim().isEmpty) {
      error = "Serial number is required";
    } else {
      error = null;
    }

    state = state.copyWith(
      serialNumber: value,
      serialNumberError: error,
      overrideSerialError: true,
    );
  }

  void updateNozzleNumberAt(int index, String value) {
    final updatedErrors = List<String?>.from(state.nozzleNumberErrors);
    if (updatedErrors.length <= index) {
      updatedErrors.length = index + 1;
    }

    updatedErrors[index] =
        value.trim().isEmpty ? "Nozzle number required" : null;

    state = state.copyWith(
      nozzleNumberErrors: updatedErrors,
      overrideNozzleErrors: true,
    );
  }

  void updateFuelTypeAt(int index, String value) {
    final updatedErrors = List<String?>.from(state.fuelTypeErrors);
    if (updatedErrors.length <= index) {
      updatedErrors.length = index + 1;
    }

    updatedErrors[index] = value.trim().isEmpty ? "Fuel type is required" : null;

    state = state.copyWith(
      fuelTypeErrors: updatedErrors,
      overrideFuelErrors: true,
    );
  }
=======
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
>>>>>>> Stashed changes
}
