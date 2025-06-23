import 'package:efuelsoft/model/pump_detail_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PumpDetailsNotifier extends StateNotifier<PumpDetails> {
  PumpDetailsNotifier() : super(PumpDetails());

  // Pump Name
  String _pumpName = '';
  String get pumpName => _pumpName;
  String? _pumpNameError;
  String? get pumpNameError => _pumpNameError;

  // OMC
  String _omc = '';
  String get omc => _omc;
  String? _omcError;
  String? get omcError => _omcError;

  // State
  String _stateName = '';
  String get stateName => _stateName;
  String? _stateError;
  String? get stateError => _stateError;

  // City
  String _city = '';
  String get city => _city;
  String? _cityError;
  String? get cityError => _cityError;

  // Address
  String _address = '';
  String get address => _address;
  String? _addressError;
  String? get addressError => _addressError;

  // Zip Code
  String _zipCode = '';
  String get zipCode => _zipCode;
  String? _zipCodeError;
  String? get zipCodeError => _zipCodeError;

  // Email
  String _email = '';
  String get email => _email;
  String? _emailError;
  String? get emailError => _emailError;

  // Validation & Update methods

  void updatePumpName(String name) {
    _pumpName = name;
    state = state.copyWith(pumpName: name);
    _pumpNameError = name.trim().isEmpty ? "Full name is required" : null;
  }

  void updateOMC(String omc) {
    _omc = omc;
    state = state.copyWith(omc: omc);
    _omcError = omc.trim().isEmpty ? "Please select your OMC" : null;
  }

  void updateState(String stateName) {
    _stateName = stateName;
    state = state.copyWith(state: stateName);
    _stateError = stateName.trim().isEmpty ? "State is required" : null;
  }

  void updateCity(String city) {
    _city = city;
    state = state.copyWith(city: city);
    _cityError = city.trim().isEmpty ? "City is required" : null;
  }

  void updateAddress(String address) {
    _address = address;
    state = state.copyWith(address: address);
    _addressError = address.trim().isEmpty ? "Address is required" : null;
  }

  void updateZipCode(String zipCode) {
    _zipCode = zipCode;
    state = state.copyWith(zipCode: zipCode);
    if (zipCode.trim().isEmpty) {
      _zipCodeError = "Zip code is required";
    } else if (zipCode.length != 6) {
      _zipCodeError = "Zip code must be 6 digits";
    } else {
      _zipCodeError = null;
    }
  }

  void updateEmail(String email) {
    _email = email;
    state = state.copyWith(email: email);
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (email.trim().isEmpty) {
      _emailError = "Email is required";
    } else if (!emailRegex.hasMatch(email)) {
      _emailError = "Enter a valid email";
    } else {
      _emailError = null;
    }
  }

  bool validateAllFields() {
    updatePumpName(_pumpName);
    updateOMC(_omc);
    updateState(_stateName);
    updateCity(_city);
    updateAddress(_address);
    updateZipCode(_zipCode);
    updateEmail(_email);

    return _pumpNameError == null &&
        _omcError == null &&
        _stateError == null &&
        _cityError == null &&
        _addressError == null &&
        _zipCodeError == null &&
        _emailError == null;
  }
}

final pumpDetailsProvider =
    StateNotifierProvider<PumpDetailsNotifier, PumpDetails>(
        (ref) => PumpDetailsNotifier());
