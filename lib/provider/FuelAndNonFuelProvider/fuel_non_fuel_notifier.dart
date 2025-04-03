// import 'package:efuelsoft/provider/FuelAndNonFuelProvider/fuel_non_fuel_provider.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../utility/strings_utility.dart';



// class FuelAndNonFuelNotifier extends StateNotifier<Map<String, FuelAndNonFuelState>> {
//   FuelAndNonFuelNotifier() : super({});

//   /// Add a new vehicle to the list
//   void addVehicle(String vehicleId) {
//     if (!state.containsKey(vehicleId)) {
//       state = {...state, vehicleId: FuelAndNonFuelState()};
//     }
//   }

//   /// Remove a vehicle from the list
//   void removeVehicle(String vehicleId) {
//     final newState = {...state};
//     newState.remove(vehicleId);
//     state = newState;
//   }

//   /// Set driver name for a specific vehicle
//   void setDriverName(String vehicleId, String value) {
//     if (state.containsKey(vehicleId)) {
//       state[vehicleId]?.setDriverName(value);
//     }
//   }

//   /// Set vehicle number for a specific vehicle
//   void setVehicleNumber(String vehicleId, String value) {
//     if (state.containsKey(vehicleId)) {
//       state[vehicleId]?.setVehicleNumber(value);
//     }
//   }

//   /// Set liters for a specific vehicle
//   void setLiters(String vehicleId, String value) {
//     if (state.containsKey(vehicleId)) {
//       state[vehicleId]?.setLiters(value);
//     }
//   }

//   /// Check if a specific vehicle's input is valid
//   bool isValid(String vehicleId) {
//     return state[vehicleId]?.isValid ?? false;
//   }
// }

// /// Riverpod provider for managing multiple vehicles
// final fuelAndNonFuelProvider = StateNotifierProvider<FuelAndNonFuelNotifier, Map<String, FuelAndNonFuelState>>(
//   (ref) => FuelAndNonFuelNotifier(),
// );
// // class FuelAndNonFuelState extends ChangeNotifier {
// // // class FuelAndNonFuelNotifier extends StateNotifier<Map<int, FuelAndNonFuelState>> {

// //   String _driverFullName = '';
// //   String _vehicleNumber = '';
// //   String _liters = '';

// //   String? _driverFullNameError;
// //   String? _vehicleNumberError;
// //   String? _litersError;

// //   /// Getters for retrieving input values
// //   String get driverFullName => _driverFullName;
// //   String get vehicleNumber => _vehicleNumber;
// //   String get liters => _liters;

// //   /// Getters for retrieving validation errors
// //   String? get driverFullNameError => _driverFullNameError;
// //   String? get vehicleNumberError => _vehicleNumberError;
// //   String? get litersError => _litersError;

// //   /// Updates the driver's name and validates it
// //   void setDriverName(int index, String value) {
// //     _driverFullName = value;
// //     _validateDriverName();
// //     notifyListeners();
// //   }

// //   /// Validates the driver's name field
// //   void _validateDriverName() {
// //     _driverFullNameError = _driverFullName.isEmpty ? "Name is required" : null;
// //   }

// //   /// Updates the vehicle number and validates it
// //   void setVehicleNumber(String value) {
// //     _vehicleNumber = value;
// //     _validateVehicleNumber();
// //     notifyListeners();
// //   }

// //   /// Validates the vehicle number field
// //   void _validateVehicleNumber() {
// //     _vehicleNumberError =
// //         _vehicleNumber.isEmpty ? StringsUtil.EMAIL_REQUIRED_TXT : null;
// //   }

// //   /// Updates the liters value and validates it
// //   void setLiters(String value) {
// //     _liters = value;
// //     _validateLiters();
// //     notifyListeners();
// //   }

// //   /// Validates the liters field
// //   void _validateLiters() {
// //     _litersError = _liters.isEmpty ? "Liters is required" : null;
// //   }

// //   /// Returns `true` if all fields are valid, otherwise `false`
// //   bool get isValid => _driverFullNameError == null && _litersError == null;

// //   /// Returns `true` if the inputs are valid, otherwise `false`.
// //   bool validateInputs(
// //       BuildContext context, String vehicleNumber, String liters) {
// //     setVehicleNumber(vehicleNumber);
// //     setLiters(liters);
// //     return isValid;
// //   }
// // }

// // final fuelAndNonFuelProvider =
// //     ChangeNotifierProvider((ref) => FuelAndNonFuelState());
