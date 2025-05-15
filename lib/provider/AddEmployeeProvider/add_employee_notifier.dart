import 'package:flutter/material.dart';

/**
 * class ShiftLeaveRequestState
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * This is the ChangeNotifer of LoginScreen .It will validate the loginScreen fields
 * */
class AddEmployeeState extends ChangeNotifier {
  String _fullName = '';
  String _phoneNumber = '';
  String _secondaryContact = '';
  String _bloodGroup = '';
  String _dateOfJoin = '';
  String _uomQuantity = '';
  String _price = '';

  String get fullName => _fullName;
  String get phoneNumber => _phoneNumber;
  String get secondaryContact => _secondaryContact;
  String get bloodGroup => _bloodGroup;
  String get dateOfJoin => _dateOfJoin;
  String get uomQuandity => _uomQuantity;
  String get price => _price;

  // Error messages
  String? _fullNameError;
  String? _phoneNumberError;
  String? _secondaryContactError;

  String? _dateOfJoinError;
  String? _bloodGroupError;
  String? _uomQuantityError;
  String? _priceError;

  String? get fullNameError => _fullNameError;
  String? get phoneNumberError => _phoneNumberError;
  String? get secondaryContactError => _secondaryContactError;

  String? get bloodGroupError => _bloodGroupError;
  String? get dateOfJoinError => _dateOfJoinError;
  String? get uomQuantityError => _uomQuantityError;
  String? get priceError => _priceError;

  void setFullName(String value) {
    _fullName = value;
    _validateFullName();
    notifyListeners();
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
      _secondaryContactError = "Secondary contact is required";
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

  void setUomQuantity(String value) {
    _uomQuantity = value;
    _validateUomQuantity();
    notifyListeners();
  }

  void _validateUomQuantity() {
    if (_uomQuantity.isEmpty) {
      _uomQuantityError = "Uom quantity is required";
    } else {
      _uomQuantityError = null;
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

  bool get isFuelStockValid {
    return _fullNameError == null &&
        _phoneNumberError == null &&
        _bloodGroupError == null &&
        _secondaryContactError == null;
  }

  bool validateEmployee(BuildContext context, String name, String phone,
      String secondaryContact, String blood) {
    setFullName(name);
    setPhoneNumber(phone);
    setsecondaryContact(secondaryContact);
    setbloodGroup(blood);
    if (isFuelStockValid) {
      return true;
    } else {
      return false;
    }
  }
}
