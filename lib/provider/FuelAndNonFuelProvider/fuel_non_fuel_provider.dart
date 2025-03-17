import 'package:flutter_riverpod/flutter_riverpod.dart';

class FuelAndNonFuelNotifier
    extends StateNotifier<Map<String, ValidationState>> {
  FuelAndNonFuelNotifier() : super({});
 
  void setDriverName(String vehicleId, String name) {
    state = {
      ...state,
      vehicleId: state[vehicleId]?.copyWith(
            driverFullNameError: name.isEmpty ? "Required" : null,
          ) ??
          ValidationState(
              driverFullNameError: name.isEmpty ? "Required" : null),
    };
  }

  void setVehicleNumber(String vehicleId, String number) {
    state = {
      ...state,
      vehicleId: state[vehicleId]?.copyWith(
              vehicleNumberError: number.isEmpty ? "Required" : null) ??
          ValidationState(
              vehicleNumberError: number.isEmpty ? "Required" : null)
    };
  }

  void setLiters(String vehicleId, String liters) {
    state = {
      ...state,
      vehicleId: state[vehicleId]
              ?.copyWith(litersError: liters.isEmpty ? "Required" : null) ??
          ValidationState(litersError: liters.isEmpty ? "Required" : null)
    };
  }
}

class ValidationState {
  final String? driverFullNameError;
  final String? vehicleNumberError;
  final String? litersError;

  ValidationState({
    this.driverFullNameError,
    this.vehicleNumberError,
    this.litersError,
  });

  ValidationState copyWith({
    String? driverFullNameError,
    String? vehicleNumberError,
    String? litersError,
  }) {
    return ValidationState(
      driverFullNameError: driverFullNameError ?? this.driverFullNameError,
      vehicleNumberError: vehicleNumberError ?? this.vehicleNumberError,
      litersError: litersError ?? this.litersError,
    );
  }
}

final fuelAndNonFuelNotifierProvider =
    StateNotifierProvider<FuelAndNonFuelNotifier, Map<String, ValidationState>>(
        (ref) => FuelAndNonFuelNotifier());
