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
class AddPurchaseState extends ChangeNotifier {
  String _fromDate = '';
  String _toDate = '';
  String _purpose = '';
  String _advanceAmount = '';
  String _vendorName = '';
  String _invoiceNumber = '';

  String _litres = '';
  String _baseValue = '';
  String _vat = '';
  String _tcs = '';
  String _msAmount = '';

  String get fromDate => _fromDate;
  String get toDate => _toDate;
  String get purpose => _purpose;
  String get advanceAmount => _advanceAmount;
  String get vendorName => _vendorName;
  String get invoiceNumber => _invoiceNumber;

  // Error messages
  String? _fromDateError;
  String? _toDateError;
  String? _purposeError;
  String? _advanceAmountError;
  String? _vendorNameError;
  String? _invoiceNumberError;

  String? _litresError;
  String? _baseValueError;
  String? _vatError;
  String? _tcsError;
  String? _msAmountError;

  String? get fromDateError => _fromDateError;
  String? get toDateError => _toDateError;
  String? get purposeError => _purposeError;
  String? get advanceAmountError => _advanceAmountError;
  String? get vendorNameError => _vendorNameError;
  String? get invoiceNumberError => _invoiceNumberError;

  String? get litresError => _litresError;
  String? get baseValueError => _baseValueError;
  String? get vatError => _vatError;
  String? get tcsError => _tcsError;
  String? get msAmountError => _msAmountError;

  void setVendorName(String value) {
    _vendorName = value;
    _validateVendorName();
    notifyListeners();
  }

  void _validateVendorName() {
    if (_vendorName.isEmpty) {
      _vendorNameError = "Vendor name is required";
      // StringsUtil.NAME_REQUIRED_TXT;
    } else {
      _vendorNameError = null;
    }
  }

  void setInvoiceNumber(String value) {
    _invoiceNumber = value;
    _validateInvoiceNumber();
    notifyListeners();
  }

  void _validateInvoiceNumber() {
    if (_invoiceNumber.isEmpty) {
      _invoiceNumberError = "Invoice number is required";
      // StringsUtil.NAME_REQUIRED_TXT;
    } else {
      _invoiceNumberError = null;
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

  void setLitres(String value) {
    _litres = value;
    _litresError = _validateNumberField(value, "MS (In Liter)");
    notifyListeners();
  }

  void setBaseValue(String value) {
    _baseValue = value;
    _baseValueError = _validateNumberField(value, "Base Value");
    notifyListeners();
  }

  void setVat(String value) {
    _vat = value;
    _vatError = _validateNumberField(value, "VAT");
    notifyListeners();
  }

  void setTcs(String value) {
    _tcs = value;
    _tcsError = _validateNumberField(value, "TCS");
    notifyListeners();
  }

  void setMsAmount(String value) {
    _msAmount = value;
    _msAmountError = _validateNumberField(value, "MS Amount");
    notifyListeners();
  }

  String? _validateNumberField(String value, String label) {
    if (value.trim().isEmpty) return "$label is required";
    if (double.tryParse(value) == null) return "$label must be a number";
    return null;
  }

  bool get isValid =>
      _litresError == null &&
      _baseValueError == null &&
      _vatError == null &&
      _tcsError == null &&
      _msAmountError == null;
// }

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
  }

  void setAdvanceAmount(String value) {
    _advanceAmount = value;
    _validateAdvanceAmount();
    notifyListeners();
  }

  void _validateAdvanceAmount() {
    if (_advanceAmount.isEmpty) {
      _advanceAmountError = "Advance amount is required";
    } else {
      _advanceAmountError = null;
    }
  }

  bool get isValids {
    return _fromDateError == null && _purposeError == null;
  }

  bool login(BuildContext context, String email, String password) {
    setToDate(email);
    setPurpose(password);

    if (isValids) {
      return true;
    } else {
      return false;
    }
  }
}
