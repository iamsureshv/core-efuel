// // import 'package:flutter/material.dart';
// // import 'package:flutter_riverpod/flutter_riverpod.dart';

// // class DispensingUnitFormState {
// //   final String? serialNumber;
// //   final String? serialNumberError;
// //   final List<String?> nozzleNumberErrors;
// //   final List<String?> fuelTypeErrors;

// //   DispensingUnitFormState({
// //     this.serialNumber,
// //     this.serialNumberError,
// //     this.nozzleNumberErrors = const [],
// //     this.fuelTypeErrors = const [],
// //   });

// //   DispensingUnitFormState copyWith({
// //     String? serialNumber,
// //     String? serialNumberError,
// //     List<String?>? nozzleNumberErrors,
// //     List<String?>? fuelTypeErrors,
// //     bool overrideSerialError = false,
// //     bool overrideNozzleErrors = false,
// //     bool overrideFuelErrors = false,
// //   }) {
// //     return DispensingUnitFormState(
// //       serialNumber: serialNumber ?? this.serialNumber,
// //       serialNumberError:
// //           overrideSerialError ? serialNumberError : this.serialNumberError,
// //       nozzleNumberErrors: overrideNozzleErrors
// //           ? nozzleNumberErrors ?? []
// //           : this.nozzleNumberErrors,
// //       fuelTypeErrors:
// //           overrideFuelErrors ? fuelTypeErrors ?? [] : this.fuelTypeErrors,
// //     );
// //   }
// // }

// // class DispensingUnitFormNotifier
// //     extends StateNotifier<DispensingUnitFormState> {
// //   DispensingUnitFormNotifier() : super(DispensingUnitFormState());

  

// //   bool validateForm({
// //     required String serialNumber,
// //     required List<TextEditingController> nozzleControllers,
// //     required List<String?> fuelTypes,
// //   }) {
// //     bool isValid = true;

// //     String? serialError;
// //     if (serialNumber.trim().isEmpty) {
// //       serialError = "Serial number is required";
// //       isValid = false;
// //     }

// //     final nozzleErrors = <String?>[];
// //     final fuelErrors = <String?>[];

// //     for (int i = 0; i < nozzleControllers.length; i++) {
// //       final nozzle = nozzleControllers[i].text;
// //       final fuelType = fuelTypes[i];

// //       final nozzleError = nozzle.isEmpty ? "Nozzle number required" : null;
// //       final fuelError =
// //           fuelType == null || fuelType.isEmpty ? "Fuel type required" : null;

// //       nozzleErrors.add(nozzleError);
// //       fuelErrors.add(fuelError);

// //       if (nozzleError != null || fuelError != null) {
// //         isValid = false;
// //       }
// //     }

// //     state = state.copyWith(
// //       serialNumber: serialNumber,
// //       serialNumberError: serialError,
// //       nozzleNumberErrors: nozzleErrors,
// //       fuelTypeErrors: fuelErrors,
// //       overrideSerialError: true,
// //       overrideNozzleErrors: true,
// //       overrideFuelErrors: true,
// //     );

// //     return isValid;
// //   }

// //   void updateSerialNumber(String value) {
// //     String? error;
// //     if (value.trim().isEmpty) {
// //       error = "Serial number is required";
// //     } else {
// //       error = null;
// //     }

// //     state = state.copyWith(
// //       serialNumber: value,
// //       serialNumberError: error,
// //       overrideSerialError: true,
// //     );
// //   }

// //   void updateNozzleNumberAt(int index, String value) {
// //     final updatedErrors = List<String?>.from(state.nozzleNumberErrors);
// //     if (updatedErrors.length <= index) {
// //       updatedErrors.length = index + 1;
// //     }

// //     updatedErrors[index] =
// //         value.trim().isEmpty ? "Nozzle number required" : null;

// //     state = state.copyWith(
// //       nozzleNumberErrors: updatedErrors,
// //       overrideNozzleErrors: true,
// //     );
// //   }

// //   void updateFuelTypeAt(int index, String value) {
// //     final updatedErrors = List<String?>.from(state.fuelTypeErrors);
// //     if (updatedErrors.length <= index) {
// //       updatedErrors.length = index + 1;
// //     }

// //     updatedErrors[index] =
// //         value.trim().isEmpty ? "Fuel type is required" : null;

// //     state = state.copyWith(
// //       fuelTypeErrors: updatedErrors,
// //       overrideFuelErrors: true,
// //     );
// //   }
// // }




// import 'package:efuelsoft/common/app_imports.dart';

// class DispensingUnitFormState {
//   final String? serialNumber;
//   final String? serialNumberError;
//   final List<String?> nozzleNumberErrors;
//   final List<String?> fuelTypeErrors;
//   final List<String?> tankNumberErrors;

//   DispensingUnitFormState({
//     this.serialNumber,
//     this.serialNumberError,
//     this.nozzleNumberErrors = const [],
//     this.fuelTypeErrors = const [],
//     this.tankNumberErrors = const [], 
//   });

//   DispensingUnitFormState copyWith({
//     String? serialNumber,
//     String? serialNumberError,
//     List<String?>? nozzleNumberErrors,
//     List<String?>? fuelTypeErrors,
//     List<String?>? tankNumberErrors, 
//     bool overrideSerialError = false,
//     bool overrideNozzleErrors = false,
//     bool overrideFuelErrors = false,
//     bool overrideTankErrors = false, 
//   }) {
//     return DispensingUnitFormState(
//       serialNumber: serialNumber ?? this.serialNumber,
//       serialNumberError:
//           overrideSerialError ? serialNumberError : this.serialNumberError,
//       nozzleNumberErrors: overrideNozzleErrors
//           ? nozzleNumberErrors ?? []
//           : this.nozzleNumberErrors,
//       fuelTypeErrors:
//           overrideFuelErrors ? fuelTypeErrors ?? [] : this.fuelTypeErrors,
//       tankNumberErrors:
//           overrideTankErrors ? tankNumberErrors ?? [] : this.tankNumberErrors,
//     );
//   }
// }
// class DispensingUnitFormNotifier extends StateNotifier<DispensingUnitFormState> {
//   DispensingUnitFormNotifier() : super(DispensingUnitFormState());

//   bool validateForm({
//     required String serialNumber,
//     required List<TextEditingController> nozzleControllers,
//     required List<String?> fuelTypes,
//     required List<String?> tankNumbers, 
//   }) {
//     bool isValid = true;

//     String? serialError;
//     if (serialNumber.trim().isEmpty) {
//       serialError = "Serial number is required";
//       isValid = false;
//     }

//     final nozzleErrors = <String?>[];
//     final fuelErrors = <String?>[];
//     final tankErrors = <String?>[];

//     for (int i = 0; i < nozzleControllers.length; i++) {
//       final nozzle = nozzleControllers[i].text;
//       final fuelType = fuelTypes[i];
//       final tankNumber = tankNumbers[i];

//       final nozzleError = nozzle.trim().isEmpty ? "Nozzle number required" : null;
//       final fuelError = fuelType == null || fuelType.trim().isEmpty
//           ? "Fuel type required"
//           : null;
//       final tankError =
//           tankNumber == null || tankNumber.trim().isEmpty ? "Tank number required" : null;

//       nozzleErrors.add(nozzleError);
//       fuelErrors.add(fuelError);
//       tankErrors.add(tankError);

//       if (nozzleError != null || fuelError != null || tankError != null) {
//         isValid = false;
//       }
//     }

//     state = state.copyWith(
//       serialNumber: serialNumber,
//       serialNumberError: serialError,
//       nozzleNumberErrors: nozzleErrors,
//       fuelTypeErrors: fuelErrors,
//       tankNumberErrors: tankErrors,
//       overrideSerialError: true,
//       overrideNozzleErrors: true,
//       overrideFuelErrors: true,
//       overrideTankErrors: true, 
//     );

//     return isValid;
//   }

//   void updateSerialNumber(String value) {
//     String? error = value.trim().isEmpty ? "Serial number is required" : null;

//     state = state.copyWith(
//       serialNumber: value,
//       serialNumberError: error,
//       overrideSerialError: true,
//     );
//   }

//   void updateNozzleNumberAt(int index, String value) {
//     final updatedErrors = List<String?>.from(state.nozzleNumberErrors);
//     if (updatedErrors.length <= index) {
//       updatedErrors.length = index + 1;
//     }

//     updatedErrors[index] = value.trim().isEmpty ? "Nozzle number required" : null;

//     state = state.copyWith(
//       nozzleNumberErrors: updatedErrors,
//       overrideNozzleErrors: true,
//     );
//   }

//   void updateFuelTypeAt(int index, String value) {
//     final updatedErrors = List<String?>.from(state.fuelTypeErrors);
//     if (updatedErrors.length <= index) {
//       updatedErrors.length = index + 1;
//     }

//     updatedErrors[index] = value.trim().isEmpty ? "Fuel type is required" : null;

//     state = state.copyWith(
//       fuelTypeErrors: updatedErrors,
//       overrideFuelErrors: true,
//     );
//   }

//   void updateTankNumberAt(int index, String? value) {
//     final updatedErrors = List<String?>.from(state.tankNumberErrors);
//     if (updatedErrors.length <= index) {
//       updatedErrors.length = index + 1;
//     }

//     updatedErrors[index] = value == null || value.trim().isEmpty
//         ? "Tank number is required"
//         : null;

//     state = state.copyWith(
//       tankNumberErrors: updatedErrors,
//       overrideTankErrors: true,
//     );
//   }
// }
import 'package:efuelsoft/common/app_imports.dart';

class DispensingUnitFormState {
  final String? serialNumber;
  final String? serialNumberError;
  final List<String?> nozzleNumberErrors;
  final List<String?> fuelTypeErrors;
  final List<String?> tankNumberErrors;

  DispensingUnitFormState({
    this.serialNumber,
    this.serialNumberError,
    this.nozzleNumberErrors = const [],
    this.fuelTypeErrors = const [],
    this.tankNumberErrors = const [],
  });

  DispensingUnitFormState copyWith({
    String? serialNumber,
    String? serialNumberError,
    List<String?>? nozzleNumberErrors,
    List<String?>? fuelTypeErrors,
    List<String?>? tankNumberErrors,
    bool overrideSerialError = false,
    bool overrideNozzleErrors = false,
    bool overrideFuelErrors = false,
    bool overrideTankErrors = false,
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
      tankNumberErrors:
          overrideTankErrors ? tankNumberErrors ?? [] : this.tankNumberErrors,
    );
  }
}

class DispensingUnitFormNotifier
    extends StateNotifier<DispensingUnitFormState> {
  DispensingUnitFormNotifier() : super(DispensingUnitFormState());

  bool validateForm({
    required String serialNumber,
    required List<TextEditingController> nozzleControllers,
    required List<String?> fuelTypes,
    required List<String?> tankNumbers,
    required List<String?> closingReadings,
  }) {
    bool isValid = true;

    String? serialError;
    if (serialNumber.trim().isEmpty) {
      serialError = "Serial number is required";
      isValid = false;
    }

    final nozzleErrors = <String?>[];
    final fuelErrors = <String?>[];
    final tankErrors = <String?>[];

    for (int i = 0; i < nozzleControllers.length; i++) {
      final nozzle = nozzleControllers[i].text;
      final fuelType = fuelTypes[i];
      final tankNumber = tankNumbers[i];

      final nozzleError =
          nozzle.trim().isEmpty ? "Nozzle number required" : null;
      final fuelError =
          fuelType == null || fuelType.trim().isEmpty ? "Fuel type required" : null;
      final tankError =
          tankNumber == null || tankNumber.trim().isEmpty ? "Tank number required" : null;

      nozzleErrors.add(nozzleError);
      fuelErrors.add(fuelError);
      tankErrors.add(tankError);

      if (nozzleError != null || fuelError != null || tankError != null) {
        isValid = false;
      }
    }

    state = state.copyWith(
      serialNumber: serialNumber,
      serialNumberError: serialError,
      nozzleNumberErrors: nozzleErrors,
      fuelTypeErrors: fuelErrors,
      tankNumberErrors: tankErrors,
      overrideSerialError: true,
      overrideNozzleErrors: true,
      overrideFuelErrors: true,
      overrideTankErrors: true,
    );

    return isValid;
  }

  void updateSerialNumber(String value) {
    String? error = value.trim().isEmpty ? "Serial number is required" : null;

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

  void updateTankNumberAt(int index, String? value) {
    final updatedErrors = List<String?>.from(state.tankNumberErrors);
    if (updatedErrors.length <= index) {
      updatedErrors.length = index + 1;
    }
    updatedErrors[index] =
        value == null || value.trim().isEmpty ? "Tank number is required" : null;

    state = state.copyWith(
      tankNumberErrors: updatedErrors,
      overrideTankErrors: true,
    );
  }
}