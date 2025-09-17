import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CompitatorAnalysisState {
  final String? serialNumber;
  final String? serialNumberError;
  final List<String?> nozzleNumberErrors;
  final List<String?> fuelTypeErrors;

  CompitatorAnalysisState({
    this.serialNumber,
    this.serialNumberError,
    this.nozzleNumberErrors = const [],
    this.fuelTypeErrors = const [],
  });

  CompitatorAnalysisState copyWith({
    String? serialNumber,
    String? serialNumberError,
    List<String?>? nozzleNumberErrors,
    List<String?>? fuelTypeErrors,
    bool overrideSerialError = false,
    bool overrideNozzleErrors = false,
    bool overrideFuelErrors = false,
  }) {
    return CompitatorAnalysisState(
      serialNumber: serialNumber ?? this.serialNumber,
      serialNumberError:
          overrideSerialError ? serialNumberError : this.serialNumberError,
      nozzleNumberErrors: overrideNozzleErrors
          ? nozzleNumberErrors ?? []
          : this.nozzleNumberErrors,
      fuelTypeErrors:
          overrideFuelErrors ? fuelTypeErrors ?? [] : this.fuelTypeErrors,
    );
  }
}

class CompitatorAnalysisNotifier
    extends StateNotifier<CompitatorAnalysisState> {
  CompitatorAnalysisNotifier() : super(CompitatorAnalysisState());

  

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

    updatedErrors[index] =
        value.trim().isEmpty ? "Fuel type is required" : null;

    state = state.copyWith(
      fuelTypeErrors: updatedErrors,
      overrideFuelErrors: true,
    );
  }
}
final compitatorProvider =
    StateNotifierProvider<CompitatorAnalysisNotifier, CompitatorAnalysisState>(
  (ref) => CompitatorAnalysisNotifier(),
);