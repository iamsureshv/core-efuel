import 'package:flutter_riverpod/flutter_riverpod.dart';

class FuelAndNonFuelState {
  String driverFullName;
  String vehicleNumber;
  String liters;

  String? driverFullNameError;
  String? vehicleNumberError;
  String? litersError;

  FuelAndNonFuelState({
    this.driverFullName = '',
    this.vehicleNumber = '',
    this.liters = '',
    this.driverFullNameError,
    this.vehicleNumberError,
    this.litersError,
  });

  // Copy method for immutability
  FuelAndNonFuelState copyWith({
    String? driverFullName,
    String? vehicleNumber,
    String? liters,
    String? driverFullNameError,
    String? vehicleNumberError,
    String? litersError,
  }) {
    return FuelAndNonFuelState(
      driverFullName: driverFullName ?? this.driverFullName,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      liters: liters ?? this.liters,
      driverFullNameError: driverFullNameError,
      vehicleNumberError: vehicleNumberError,
      litersError: litersError,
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

  // void setLiters(String vehicleId, String liters) {
  // void setLiters(String vehicleId, String liters, {bool fullTank = false}) {
  //   state = {
  //     ...state,
  //     vehicleId: state[vehicleId]?.copyWith(
  //           liters: liters,
  //           litersError: liters.isEmpty ? "Liters is required" : null,
  //         ) ??
  //         FuelAndNonFuelState(
  //             liters: liters,
  //             litersError: liters.isEmpty ? "Liters is required" : null),
  //   };
  // }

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
}

// Riverpod Provider
final fuelAndNonFuelProvider = StateNotifierProvider<FuelAndNonFuelNotifier,
    Map<String, FuelAndNonFuelState>>(
  (ref) => FuelAndNonFuelNotifier(),
);


// class FuelAndNonFuelState extends ChangeNotifier {
//   String _driverFullName = '';
//   String _vehicleNumber = '';
//   String _liters = '';

//   String? _driverFullNameError;
//   String? _vehicleNumberError;
//   String? _litersError;

//   /// Getters for retrieving input values
//   String get driverFullName => _driverFullName;
//   String get vehicleNumber => _vehicleNumber;
//   String get liters => _liters;

//   /// Getters for retrieving validation errors
//   String? get driverFullNameError => _driverFullNameError;
//   String? get vehicleNumberError => _vehicleNumberError;
//   String? get litersError => _litersError;

//   /// Updates the driver's name and validates it
//   void setDriverName(String value) {
//     _driverFullName = value;
//     _validateDriverName();
//     notifyListeners();
//   }

//   /// Validates the driver's name field
//   void _validateDriverName() {
//     _driverFullNameError = _driverFullName.isEmpty ? "Name is required" : null;
//   }

//   /// Updates the vehicle number and validates it
//   void setVehicleNumber(String value) {
//     _vehicleNumber = value;
//     _validateVehicleNumber();
//     notifyListeners();
//   }

//   /// Validates the vehicle number field
//   void _validateVehicleNumber() {
//     _vehicleNumberError =
//         _vehicleNumber.isEmpty ? StringsUtil.EMAIL_REQUIRED_TXT : null;
//   }

//   /// Updates the liters value and validates it
//   void setLiters(String value) {
//     _liters = value;
//     _validateLiters();
//     notifyListeners();
//   }

//   /// Validates the liters field
//   void _validateLiters() {
//     _litersError = _liters.isEmpty ? "Liters is required" : null;
//   }

//   /// Returns `true` if all fields are valid, otherwise `false`
//   bool get isValid => _driverFullNameError == null && _litersError == null;
// }

// final fuelAndNonFuelProvider =
//     ChangeNotifierProvider((ref) => FuelAndNonFuelState());


