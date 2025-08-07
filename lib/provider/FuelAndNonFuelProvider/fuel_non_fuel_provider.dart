import 'package:flutter_riverpod/flutter_riverpod.dart';

class FuelAndNonFuelState {
  String driverFullName;
  String vehicleNumber;
  String liters;
  String approvedliters;

  String? driverFullNameError;
  String? vehicleNumberError;
  String? litersError;
  String? approvedLitersError;

  FuelAndNonFuelState({
    this.driverFullName = '',
    this.vehicleNumber = '',
    this.liters = '',
    this.approvedliters = '',
    this.driverFullNameError,
    this.vehicleNumberError,
    this.litersError,
    this.approvedLitersError,
  });

  // Copy method for immutability
  FuelAndNonFuelState copyWith({
    String? driverFullName,
    String? vehicleNumber,
    String? liters,
    String? approvedliters,
    String? driverFullNameError,
    String? vehicleNumberError,
    String? litersError,
    String? approvedLitersError,
  }) {
    return FuelAndNonFuelState(
      driverFullName: driverFullName ?? this.driverFullName,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      liters: liters ?? this.liters,
      approvedliters: approvedliters ?? this.approvedliters,
      driverFullNameError: driverFullNameError,
      vehicleNumberError: vehicleNumberError,
      litersError: litersError,
      approvedLitersError: approvedLitersError,
//
    );
  }
}

// Notifier to manage multiple vehicles
class FuelAndNonFuelNotifier
    extends StateNotifier<Map<String, FuelAndNonFuelState>> {
  FuelAndNonFuelNotifier() : super({});

  void setDriverName(String vehicleId, String name) {
    state = {
      ...state,
      vehicleId: state[vehicleId]?.copyWith(
            driverFullName: name,
            driverFullNameError: name.isEmpty ? "Name is required" : null,
          ) ??
          FuelAndNonFuelState(
              driverFullName: name,
              driverFullNameError: name.isEmpty ? "Name is required" : null),
    };
  }

  void setVehicleNumber(String vehicleId, String number) {
    state = {
      ...state,
      vehicleId: state[vehicleId]?.copyWith(
            vehicleNumber: number,
            vehicleNumberError:
                number.isEmpty ? "Vehicle Number is required" : null,
          ) ??
          FuelAndNonFuelState(
              vehicleNumber: number,
              vehicleNumberError:
                  number.isEmpty ? "Vehicle Number is required" : null),
    };
  }

  void setLiters(String vehicleId, String liters, {bool fullTank = false}) {
    state = {
      ...state,
      vehicleId: state[vehicleId]?.copyWith(
            liters: liters,
            litersError:
                fullTank || liters.isNotEmpty ? null : "Liters is required",
          ) ??
          FuelAndNonFuelState(
              liters: liters,
              litersError:
                  fullTank || liters.isNotEmpty ? null : "Liters is required"),
    };
  }

  void setApprovedLiters(String vehicleId, String liters) {
    final errorText = liters.isEmpty ? "Approved liters is required" : null;
    state = {
      ...state,
      vehicleId: state[vehicleId]?.copyWith(
            approvedliters: liters,
            approvedLitersError: errorText,
          ) ??
          FuelAndNonFuelState(
            approvedliters: liters,
            approvedLitersError: errorText,
          ),
    };
  }
}

//   void setApprovedLiters(String vehicleId, String liters,
//       {bool fullTank = false}) {
//     state = {
//       ...state,
//       vehicleId: state[vehicleId]?.copyWith(
//             liters: liters,
//             litersError: fullTank || liters.isNotEmpty
//                 ? null
//                 : "Approved liters is required",
//           ) ??
//           FuelAndNonFuelState(
//               liters: liters,
//               litersError: fullTank || liters.isNotEmpty
//                   ? null
//                   : "Approved Liters is required"),
//     };
//   }
// }

// Riverpod Provider
final fuelAndNonFuelProvider = StateNotifierProvider<FuelAndNonFuelNotifier,
    Map<String, FuelAndNonFuelState>>(
  (ref) => FuelAndNonFuelNotifier(),
);
