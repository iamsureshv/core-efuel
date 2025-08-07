import 'package:flutter/material.dart';

import '../../utility/strings_utility.dart';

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
class ShiftLeaveRequestState extends ChangeNotifier {
  String _fromDate = '';
  String _toDate = '';
  String _purpose = '';
  String _advanceAmount = '';
  String _productName = '';

  String get fromDate => _fromDate;
  String get toDate => _toDate;
  String get purpose => _purpose;
  String get advanceAmount => _advanceAmount;
  String get productName => _productName;

  // Error messages
  String? _fromDateError;
  String? _toDateError;
  String? _purposeError;
  String? _advanceAmountError;
  String? _productNameError;

  String? get fromDateError => _fromDateError;
  String? get toDateError => _toDateError;
  String? get purposeError => _purposeError;
  String? get advanceAmountError => _advanceAmountError;
  String? get productNameError => _productNameError;

  void setFromDate(String value) {
    _fromDate = value;
    _validateFromDate();
    notifyListeners();
  }

  void _validateFromDate() {
    if (_fromDate.isEmpty) {
      _fromDateError = "From date is required";
      // StringsUtil.NAME_REQUIRED_TXT;
    } else {
      _fromDateError = null;
    }
  }

  // To Date validation
  void setToDate(String value) {
    _toDate = value;
    _validateTodate();
    notifyListeners();
  }

  void _validateTodate() {
    if (_toDate.isEmpty) {
      _toDateError = StringsUtil.EMAIL_REQUIRED_TXT;
    } else if (!_emailRegExp.hasMatch(_toDate)) {
      _toDateError = StringsUtil.INVALID_EMAIL;
    } else {
      _toDateError = null;
    }
  }

  void setPurpose(String value) {
    _purpose = value;
    _validatePurpose();
    notifyListeners();
  }

  void _validatePurpose() {
    _purposeError =
        _purpose.isEmpty ? 'Receiver Phone Number is required' : null;
    // if (_purpose.isEmpty) {
    //   _purposeError = StringsUtil.PURPOSE_REQUIRED_TXT;
    // } else {
    //   _purposeError = null;
    // }
  }

  void setAdvanceAmount(String value) {
    _advanceAmount = value;
    _validateAdvanceAmount();
    notifyListeners();
  }

  void setProductName(String value) {
    _productName = value;
    _validateProductName();
    notifyListeners();
  }

  void _validateProductName() {
    if (_productName.isEmpty) {
      _productNameError = "Product name is required";
      // StringsUtil.NAME_REQUIRED_TXT;
    } else {
      _productNameError = null;
    }
  }

  void _validateAdvanceAmount() {
    if (_advanceAmount.isEmpty) {
      _advanceAmountError = "Advance amount is required";
      // StringsUtil.NAME_REQUIRED_TXT;
    } else {
      _advanceAmountError = null;
    }
  }

  bool get isValid {
    return _fromDateError == null && _purposeError == null;
  }

  bool login(BuildContext context, String email, String password) {
    setToDate(email);
    setPurpose(password);

    if (isValid) {
      return true;
    } else {
      return false;
    }
  }
}
