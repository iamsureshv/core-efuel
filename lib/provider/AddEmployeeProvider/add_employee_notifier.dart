import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:flutter/material.dart';

class AddEmployeeState extends ChangeNotifier {
  String _fullName = '';
  String _phoneNumber = '';
  String _email = '';
  String _secondaryContact = '';
  String _bloodGroup = '';
  String _dateOfJoin = '';
  String _designation = '';
  String _price = '';

  String get fullName => _fullName;
  String get email => _email;

  String get phoneNumber => _phoneNumber;
  String get secondaryContact => _secondaryContact;
  String get bloodGroup => _bloodGroup;
  String get dateOfJoin => _dateOfJoin;
  String get designation => _designation;
  String get price => _price;

  // Error messages
  String? _fullNameError;
  String? _emailError;

  String? _phoneNumberError;
  String? _secondaryContactError;

  String? _dateOfJoinError;
  String? _bloodGroupError;
  String? _designationError;
  String? _priceError;

  String? get fullNameError => _fullNameError;
  String? get emailError => _emailError;

  String? get phoneNumberError => _phoneNumberError;
  String? get secondaryContactError => _secondaryContactError;

  String? get bloodGroupError => _bloodGroupError;
  String? get dateOfJoinError => _dateOfJoinError;
  String? get designationError => _designationError;
  String? get priceError => _priceError;

  String _aadharNumber = '';
  String _panNumber = '';

  String? _aadharNumberError;
  String? _panNumberError;

  String get aadharNumber => _aadharNumber;
  String get panNumber => _panNumber;

  String? get aadharNumberError => _aadharNumberError;
  String? get panNumberError => _panNumberError;

  void setFullName(String value) {
    _fullName = value;
    _validateFullName();
    notifyListeners();
  }

  void setEmail(String value) {
    _email = value;
    _validateEmail();
    notifyListeners();
  }

  final RegExp _emailRegExp = RegExp(
    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    caseSensitive: false,
    multiLine: false,
  );

  void _validateEmail() {
    if (_email.isEmpty) {
      _emailError = StringsUtil.EMAIL_REQUIRED_TXT;
    } else if (!_emailRegExp.hasMatch(_email)) {
      _emailError = StringsUtil.INVALID_EMAIL;
    } else {
      _emailError = null;
    }
  }

  void _validateFullName() {
    if (_fullName.isEmpty) {
      _fullNameError = "Full name is required";
    } else {
      _fullNameError = null;
    }
  }

  void setPhoneNumber(String value) {
    _phoneNumber = value;
    _validatePhoneNumber();
    notifyListeners();
  }

  void _validatePhoneNumber() {
    if (_phoneNumber.isEmpty) {
      _phoneNumberError = "Phone number is required";
    } else if (!RegExp(r'^[6-9]\d{9}$').hasMatch(_phoneNumber)) {
      _phoneNumberError = "Enter valid 10-digit phone number";
    } else {
      _phoneNumberError = null;
    }
  }

  void setsecondaryContact(String value) {
    _secondaryContact = value;
    _validatesecondaryContact();
    notifyListeners();
  }

  void _validatesecondaryContact() {
    if (_secondaryContact.isEmpty) {
      _secondaryContactError = "Phone number is required";
    } else if (!RegExp(r'^[6-9]\d{9}$').hasMatch(_secondaryContact)) {
      _secondaryContactError = "Enter valid 10-digit phone number";
    } else {
      _secondaryContactError = null;
    }
  }

  void setbloodGroup(String value) {
    _bloodGroup = value;
    _validatebloodGroup();
    notifyListeners();
  }

  void _validatebloodGroup() {
    if (_bloodGroup.isEmpty) {
      _bloodGroupError = "Blood group is required";
    } else {
      _bloodGroupError = null;
    }
  }

  void setdateOfJoin(String value) {
    _dateOfJoin = value;
    _validatedateOfJoin();
    notifyListeners();
  }

  void _validatedateOfJoin() {
    if (_dateOfJoin.isEmpty) {
      _dateOfJoinError = "Date of join is required";
    } else {
      _dateOfJoinError = null;
    }
  }

  void setDesignation(String value) {
    _designation = value;
    _validateDesignation();
    notifyListeners();
  }

  void _validateDesignation() {
    if (_designation.isEmpty) {
      _designationError = "Designation required";
    } else {
      _designationError = null;
    }
  }

  void setPrice(String value) {
    _price = value;
    _validatePrice();
    notifyListeners();
  }

  void _validatePrice() {
    if (_price.isEmpty) {
      _priceError = "Price  is required";
    } else {
      _priceError = null;
    }
  }

  void setAadharNumber(String value) {
    _aadharNumber = value;
    _validateAadharNumber();
    notifyListeners();
  }

  void _validateAadharNumber() {
    if (_aadharNumber.isEmpty) {
      _aadharNumberError = "Aadhar number is required";
    } else if (!RegExp(r'^\d{12}$').hasMatch(_aadharNumber)) {
      _aadharNumberError = "Invalid Aadhar number";
    } else {
      _aadharNumberError = null;
    }
  }

  void setPanNumber(String value) {
    _panNumber = value;
    _validatePanNumber();
    notifyListeners();
  }

  void _validatePanNumber() {
    if (_panNumber.isEmpty) {
      _panNumberError = "PAN number is required";
    } else if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$')
        .hasMatch(_panNumber.toUpperCase())) {
      _panNumberError = "Invalid PAN number";
    } else {
      _panNumberError = null;
    }
  }

  bool get isFuelStockValid {
    return _fullNameError == null &&
        _phoneNumberError == null &&
        _bloodGroupError == null &&
        dateOfJoinError == null &&
        designationError == null &&
        _secondaryContactError == null &&
        _aadharNumberError == null &&
        _emailError == null &&
        _panNumberError == null;
  }

  bool get isProfileValid {
    return _fullNameError == null &&
        _phoneNumberError == null &&
        _emailError == null;
  }

  bool validateEmployee(
      BuildContext context,
      String designation,
      String name,
      String phone,
      String secondaryContact,
      String blood,
      String date,
      String pan,
      String aadhar,
      String email) {
    setDesignation(designation);
    setFullName(name);
    setPhoneNumber(phone);
    setsecondaryContact(secondaryContact);
    setbloodGroup(blood);
    setdateOfJoin(date);
    setPanNumber(pan);
    setAadharNumber(aadhar);
    setEmail(email);

    if (isFuelStockValid) {
      return true;
    } else {
      return false;
    }
  }

  bool validateUserProfile(
      BuildContext context, String name, String phone, String email) {
    setFullName(name);
    setPhoneNumber(phone);
    setEmail(email);

    if (isProfileValid) {
      return true;
    } else {
      return false;
    }
  }
}
