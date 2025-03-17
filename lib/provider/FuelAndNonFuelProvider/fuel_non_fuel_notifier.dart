import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../utility/strings_utility.dart';

/// A ChangeNotifier class that manages the state and validation
/// for the Fuel and Non-Fuel Screen.
///
/// This class ensures the correctness of user inputs by validating
/// the driver’s name, vehicle number, and liters entered.
///
/// Created On: 13th March 2025
/// Copyright: @Ksnalabs
class FuelAndNonFuelState extends ChangeNotifier {
// class FuelAndNonFuelNotifier extends StateNotifier<Map<int, FuelAndNonFuelState>> {

  String _driverFullName = '';
  String _vehicleNumber = '';
  String _liters = '';

  String? _driverFullNameError;
  String? _vehicleNumberError;
  String? _litersError;

  /// Getters for retrieving input values
  String get driverFullName => _driverFullName;
  String get vehicleNumber => _vehicleNumber;
  String get liters => _liters;

  /// Getters for retrieving validation errors
  String? get driverFullNameError => _driverFullNameError;
  String? get vehicleNumberError => _vehicleNumberError;
  String? get litersError => _litersError;

  /// Updates the driver's name and validates it
  void setDriverName(int index, String value) {
    _driverFullName = value;
    _validateDriverName();
    notifyListeners();
  }

  /// Validates the driver's name field
  void _validateDriverName() {
    _driverFullNameError = _driverFullName.isEmpty ? "Name is required" : null;
  }

  /// Updates the vehicle number and validates it
  void setVehicleNumber(String value) {
    _vehicleNumber = value;
    _validateVehicleNumber();
    notifyListeners();
  }

  /// Validates the vehicle number field
  void _validateVehicleNumber() {
    _vehicleNumberError =
        _vehicleNumber.isEmpty ? StringsUtil.EMAIL_REQUIRED_TXT : null;
  }

  /// Updates the liters value and validates it
  void setLiters(String value) {
    _liters = value;
    _validateLiters();
    notifyListeners();
  }

  /// Validates the liters field
  void _validateLiters() {
    _litersError = _liters.isEmpty ? "Liters is required" : null;
  }

  /// Returns `true` if all fields are valid, otherwise `false`
  bool get isValid => _driverFullNameError == null && _litersError == null;

  /// Handles the login validation for vehicle number and liters
  ///
  /// Returns `true` if the inputs are valid, otherwise `false`.
  bool validateInputs(
      BuildContext context, String vehicleNumber, String liters) {
    setVehicleNumber(vehicleNumber);
    setLiters(liters);
    return isValid;
  }
}

// import 'package:flutter/material.dart';

// import '../../utility/strings_utility.dart';

// /**
//  * class FuelAndNonFuelState
//  * Created On 13th March 2025
//  * Copy right @Ksnalabs
//  * This is the ChangeNotifer of Fuel and Non-Fuel Screen .It will validate the Fuel and Non-Fuel Screen fields
//  * */
// class FuelAndNonFuelState extends ChangeNotifier {
//   String _driverFullName = '';
//   String _vehicleNumber = '';
//   String _liters = '';

//   String get driverFullName => _driverFullName;
//   String get vehicleNumber => _vehicleNumber;
//   String get liters => _liters;

//   String? _driverFullNameError;
//   String? _vehicleNumberError;
//   String? _litersError;

//   String? get nameError => _driverFullNameError;
//   String? get vehicleNumberError => _vehicleNumberError;
//   String? get litersError => _litersError;

//   void setDriverName(String value) {
//     _driverFullName = value;
//     _validateDriverName();
//     notifyListeners();
//   }

//   void _validateDriverName() {
//     if (_driverFullName.isEmpty) {
//       _driverFullNameError = "Name is required";
//     } else {
//       _driverFullNameError = null;
//     }
//   }

//   void setVehicleNumber(String value) {
//     _vehicleNumber = value;
//     _validateVehicleNumber();
//     notifyListeners();
//   }

//   void _validateVehicleNumber() {
//     if (_vehicleNumber.isEmpty) {
//       _vehicleNumberError = StringsUtil.EMAIL_REQUIRED_TXT;
//     } else {
//       _vehicleNumberError = null;
//     }
//   }

//   void setLiters(String value) {
//     _liters = value;
//     _validateLiters();
//     notifyListeners();
//   }

//   void _validateLiters() {
//     if (_liters.isEmpty) {
//       _litersError = "Liters is required";
//     } else {
//       _litersError = null;
//     }
//   }

//   bool get isValid {
//     return _driverFullNameError == null && _litersError == null;
//   }

//   bool login(BuildContext context, String vehicleNumber, String liters) {
//     setVehicleNumber(vehicleNumber);
//     setLiters(liters);

//     if (isValid) {
//       return true;
//     } else {
//       return false;
//     }
//   }
// }
