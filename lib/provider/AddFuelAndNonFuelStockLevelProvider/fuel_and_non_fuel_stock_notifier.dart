import 'package:efuelsoft/common/app_imports.dart';
import 'package:flutter/material.dart';

/**
 * class ShiftLeaveRequestState
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * This is the ChangeNotifer of LoginScreen .It will validate the loginScreen fields
 * */
class FuelAndNonFuelStockState extends ChangeNotifier {
  String _tankNumber = '';
  String _tankCapacity = '';
  String _currentStockLevel = '';
  String _fuelType = '';

  // String _fromDate = '';
  // String _toDate = '';
  String _productName = '';
  String _expirationDate = '';
  String _uomQuantity = '';
  String _price = '';

  String get tankNumber => _tankNumber;
  String get tankCapacity => _tankCapacity;
  String get currentStockLevel => _currentStockLevel;
  String get fuelType => _fuelType;
  // String get purpose => _purpose;
  String get productName => _productName;
  String get expirationDate => _expirationDate;
  String get uomQuandity => _uomQuantity;
  String get price => _price;

  // Error messages
  String? _tankNumberError;
  String? _tankCapacityError;
  String? _currentStockLevelError;
  String? _fuelTypeError;

  String? _expirationDateError;
  String? _productNameError;
  String? _uomQuantityError;
  String? _priceError;

  String? get tankNumberError => _tankNumberError;
  String? get tankCapacityError => _tankCapacityError;
  String? get currentStockLevelError => _currentStockLevelError;
  String? get fuelTypeError => _fuelTypeError;

  String? get productNameError => _productNameError;
  String? get expirationDateError => _expirationDateError;
  String? get uomQuantityError => _uomQuantityError;
  String? get priceError => _priceError;

  void setTankNumber(String value) {
    _tankNumber = value;
    _validateTankNumber();
    notifyListeners();
  }

  void _validateTankNumber() {
    if (_tankNumber.isEmpty) {
      _tankNumberError = "Tank number is required";
    } else {
      _tankNumberError = null;
    }
  }

  void setFuelType(String value) {
    _fuelType = value;
    _validateFuelType();
    notifyListeners();
  }

  void _validateFuelType() {
    if (_fuelType.isEmpty) {
      _fuelTypeError = "Fuel type is required";
    } else {
      _fuelTypeError = null;
    }
  }

  void setTankCapacity(String value) {
    _tankCapacity = value;
    _validateTankCapacity();
    notifyListeners();
  }

  void _validateTankCapacity() {
    if (_tankCapacity.isEmpty) {
      _tankCapacityError = "Tank capacity is required";
    } else {
      _tankCapacityError = null;
      _validateCurrentStockLevel(); // Revalidate against new capacity
    }
  }

  void setCurrentStockLevel(String value) {
    _currentStockLevel = value;
    _validateCurrentStockLevel();
    notifyListeners();
  }

  void _validateCurrentStockLevel() {
    if (_currentStockLevel.isEmpty) {
      _currentStockLevelError = "Current stock level is required";
    } else {
      _currentStockLevelError = null;
    }
  }

  void setProductName(String value) {
    _productName = value;
    _validateProductName();
    notifyListeners();
  }

  void _validateProductName() {
    if (_productName.isEmpty) {
      _productNameError = "Product name is required";
    } else {
      _productNameError = null;
    }
  }

  void setExpirationDate(String value) {
    _expirationDate = value;
    _validateExpirationDate();
    notifyListeners();
  }

  void _validateExpirationDate() {
    if (_expirationDate.isEmpty) {
      _expirationDateError = null;
    } else {
      _expirationDateError = null;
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
    return _tankNumberError == null &&
        _tankCapacityError == null &&
        _fuelTypeError == null &&
        _currentStockLevelError == null;
  }

  bool get isNonFuelValid {
    return _productNameError == null &&
        _uomQuantityError == null &&
        _expirationDateError == null &&
        _priceError == null;
  }

  bool validateStockLevel(BuildContext context, String fuelType,
      String tankNumber, String tankCapacity, String currentStockLevel) {
    setFuelType(fuelType);
    setTankNumber(tankNumber);
    setTankCapacity(tankCapacity);
    setCurrentStockLevel(currentStockLevel);

    if (isFuelStockValid) {
      return true;
    } else {
      return false;
    }
  }

  bool validateNonFuelStockLevel(BuildContext context, String productName,
      String uomQuandity, String expiryDate, String price) {
    setProductName(productName);
    setUomQuantity(uomQuandity);
    setExpirationDate(expiryDate);
    setPrice(price);

    if (isNonFuelValid) {
      return true;
    } else {
      return false;
    }
  }
}
