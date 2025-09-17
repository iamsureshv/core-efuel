import 'package:flutter/material.dart';

final RegExp _emailRegExp = RegExp(
  r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
  caseSensitive: false,
  multiLine: false,
);

/**
 * class ShiftLeaveRequestState
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * This is the ChangeNotifer of LoginScreen .It will validate the loginScreen fields
 * */
class AddExpensesState extends ChangeNotifier {
  // String
  String _fromDate = '';

  String _totalAmount = '';
  String _title = '';
  String _description = '';

  String _volume = '';

  String get fromDate => _fromDate;
  String get totalAmount => _totalAmount;
  String get title => _title;
  String get description => _description;
  String get volume => _volume;

  // Error messages
  String? _fromDateError;
  String? _totalAmountError;
  String? _titleError;
  String? _descriptionError;

  String? _volumeError;
  String? _baseValueError;
  String? _vatError;
  String? _tcsError;
  String? _msAmountError;

  String? get fromDateError => _fromDateError;
  String? get totalAmountError => _totalAmountError;
  String? get titleError => _titleError;
  String? get descriptionError => _descriptionError;
  String? get volumeError => _volumeError;

  void setTitle(String value) {
    _title = value;
    _validateTitle();
    notifyListeners();
  }

  void _validateTitle() {
    if (_title.isEmpty) {
      _titleError = "Title is required";
    } else {
      _titleError = null;
    }
  }

  void setDescription(String value) {
    _description = value;
    _validateDescription();
    notifyListeners();
  }

  void _validateDescription() {
    if (_description.isEmpty) {
      _descriptionError = "Description is required";
    } else {
      _descriptionError = null;
    }
  }

  void setFromDate(String value) {
    _fromDate = value;
    _validateFromDate();
    notifyListeners();
  }

  void _validateFromDate() {
    if (_fromDate.isEmpty) {
      _fromDateError = "From date is required";
    } else {
      _fromDateError = null;
    }
  }

  void setVolume(String value, String fuelType) {
    _volume = value;
    _volumeError = _validateVolumeField(value, "$fuelType (Price per litre)");
    notifyListeners();
  }

  String? _validateVolumeField(String value, String fieldName) {
    if (value.isEmpty) return "$fieldName is required.";

    final numValue = double.tryParse(value);
    if (numValue == null) return "Enter a valid number.";

    if (numValue >= 500) return "$fieldName must be less than 500";

    return null;
  }

  bool get isValid =>
      _volumeError == null &&
      _baseValueError == null &&
      _vatError == null &&
      _tcsError == null &&
      _msAmountError == null;

  void setTotalAmount(String value) {
    _totalAmount = value;
    _validateTotalAmount();
    notifyListeners();
  }

  void _validateTotalAmount() {
    if (_totalAmount.isEmpty) {
      _totalAmountError = "Advance amount is required";
    } else {
      _totalAmountError = null;
    }
  }

  bool get isValids {
    return _volumeError == null && totalAmountError == null;
  }

  bool get isOtherExpensesValied {
    return titleError == null &&
        totalAmountError == null &&
        descriptionError == null;
  }

  bool validateOtherExpenses(
      BuildContext context, String title, String amount, String description) {
    setTitle(title);
    setTotalAmount(amount);
    setDescription(description);

    if (isValids) {
      return true;
    } else {
      return false;
    }
  }

  bool validateCertificates(
    BuildContext context,
    String title,
  ) {
    setTotalAmount(title);

    if (isValids) {
      return true;
    } else {
      return false;
    }
  }

  bool login(
      BuildContext context, String email, String fuelType, String password) {
    setVolume(email, fuelType);
    setTotalAmount(password);

    if (isValids) {
      return true;
    } else {
      return false;
    }
  }
}
