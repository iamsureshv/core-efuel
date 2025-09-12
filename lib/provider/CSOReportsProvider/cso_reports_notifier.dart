import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CsoReportsState {
  final String? serialNumber;
  final String? serialNumberError;
  final String? fromDate;
  final String? fromDateError;
  final String? toDate;
  final String? toDateError;
  final List<TextEditingController> shortageControllers;

  final List<String?> openingStockErrors;
  final List<String?> receiptErrors;
  final List<String?> shortageErrors;

  final List<String?> nozzleNumberErrors;
  final List<String?> fuelTypeErrors;

  CsoReportsState({
    this.serialNumber,
    this.serialNumberError,
    this.fromDate,
    this.fromDateError,
    this.toDate,
    this.toDateError,
    this.shortageControllers = const [],
    this.receiptErrors = const [],
    this.openingStockErrors = const [],
    this.shortageErrors = const [],
    this.nozzleNumberErrors = const [],
    this.fuelTypeErrors = const [],
  });

  CsoReportsState copyWith({
    String? serialNumber,
    String? serialNumberError,
    String? fromDate,
    String? fromDateError,
    String? toDate,
    String? toDateError,
    List<TextEditingController>? shortageControllers,
    List<String?>? openingStockErrors,
    List<String?>? receiptErrors,
    List<String?>? shortageErrors,
    List<String?>? nozzleNumberErrors,
    List<String?>? fuelTypeErrors,
    bool overrideSerialError = false,
    bool overrideOpenStockErrors = false,
    bool overrideShortageErrors = false,
    bool overrideReceptErrors = false,
    bool overrideNozzleErrors = false,
    bool overrideFuelErrors = false,
    bool overrideShortageControllers = false,
  }) {
    return CsoReportsState(
      serialNumber: serialNumber ?? this.serialNumber,
      serialNumberError:
          overrideSerialError ? serialNumberError : this.serialNumberError,
      fromDate: fromDate ?? this.fromDate,
      fromDateError: fromDateError ?? this.fromDateError,
      toDate: toDate ?? this.toDate,
      toDateError: toDateError ?? this.toDateError,
      shortageControllers: overrideShortageControllers
          ? shortageControllers ?? []
          : this.shortageControllers,
      openingStockErrors: overrideOpenStockErrors
          ? openingStockErrors ?? []
          : this.openingStockErrors,
      receiptErrors:
          overrideReceptErrors ? receiptErrors ?? [] : this.receiptErrors,
      shortageErrors:
          overrideShortageErrors ? shortageErrors ?? [] : this.shortageErrors,
      nozzleNumberErrors: overrideNozzleErrors
          ? nozzleNumberErrors ?? []
          : this.nozzleNumberErrors,
      fuelTypeErrors:
          overrideFuelErrors ? fuelTypeErrors ?? [] : this.fuelTypeErrors,
    );
  }
}

class DispensingUnitFormNotifier extends StateNotifier<CsoReportsState> {
  DispensingUnitFormNotifier() : super(CsoReportsState());

  bool validateForm({
    required String serialNumber,
    required List<TextEditingController> shortageControllers,
  }) {
    bool isValid = true;

    String? serialError;
    if (serialNumber.trim().isEmpty) {
      serialError = "Serial number is required";
      isValid = false;
    }

    final shortageErrors = <String?>[];

    final length = shortageControllers.length;

    for (int i = 0; i < length; i++) {
      final shortageText = shortageControllers[i].text.trim();

      String? shortageError;
      if (shortageText.isEmpty) {
        shortageError = "Shortage number required";
      } else if (shortageText == "0.0" || shortageText == "0") {
        shortageError = "Shortage cannot be 0";
      } else {
        shortageError = null;
      }

      shortageErrors.add(shortageError);

      if (shortageError != null) {
        isValid = false;
      }
    }

    state = state.copyWith(
      serialNumber: serialNumber,
      serialNumberError: serialError,
      shortageControllers: shortageControllers,
      shortageErrors: shortageErrors,
      overrideSerialError: true,
      overrideShortageErrors: true,
    );

    return isValid;
  }

  void initializeErrorsForFuelItems(int itemCount) {
    state = state.copyWith(
      openingStockErrors: List.filled(itemCount, null),
      receiptErrors: List.filled(itemCount, null),
      shortageErrors: List.filled(itemCount, null),
      nozzleNumberErrors: List.filled(itemCount, null),
      fuelTypeErrors: List.filled(itemCount, null),
      overrideOpenStockErrors: true,
      overrideReceptErrors: true,
      overrideShortageErrors: true,
      overrideNozzleErrors: true,
      overrideFuelErrors: true,
    );
  }

  void updateSerialNumber(String value) {
    final error = value.trim().isEmpty ? "Serial number is required" : null;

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

  void updateOpeningStockAt(int index, String value) {
    final updatedErrors = List<String?>.from(state.openingStockErrors);
    if (updatedErrors.length <= index) {
      updatedErrors.length = index + 1;
    }

    updatedErrors[index] =
        value.trim().isEmpty ? "Opening stock is required" : null;

    state = state.copyWith(
      openingStockErrors: updatedErrors,
      overrideOpenStockErrors: true,
    );
  }

  void updateShortageAt(int index, String value) {
  final updatedErrors = List<String?>.from(state.shortageErrors);
  if (updatedErrors.length <= index) {
    updatedErrors.length = index + 1;
  }

  String trimmedValue = value.trim();
  String? error;

  if (trimmedValue.isEmpty) {
    error = "Shortage is required";
  } else if (trimmedValue == "0" || trimmedValue == "0.0") {
    error = "Shortage cannot be 0";
  } else {
    error = null;
  }

  updatedErrors[index] = error;

  state = state.copyWith(
    shortageErrors: updatedErrors,
    overrideShortageErrors: true,
  );
}


  // void updateShortageAt(int index, String value) {
  //   // Utils.ptint
  //   final updatedErrors = List<String?>.from(state.shortageErrors);
  //   if (updatedErrors.length <= index) {
  //     updatedErrors.length = index + 1;
  //   }

  //   updatedErrors[index] = value.trim().isEmpty ? "Shortage is required" : null;

  //   state = state.copyWith(
  //     shortageErrors: updatedErrors,
  //     overrideShortageErrors: true,
  //   );
  // }

  void updateReceiptAt(int index, String value) {
    final updatedErrors = List<String?>.from(state.receiptErrors);
    if (updatedErrors.length <= index) {
      updatedErrors.length = index + 1;
    }

    updatedErrors[index] = value.trim().isEmpty ? "Receipt is required" : null;

    state = state.copyWith(
      receiptErrors: updatedErrors,
      overrideReceptErrors: true,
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
