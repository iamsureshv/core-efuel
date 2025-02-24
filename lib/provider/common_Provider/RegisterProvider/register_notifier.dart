import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';

/**
 * class Registration State
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * This is the ChangeNotifer of Registartion Screen .It will validate the RegistrationScreen fields
 * */
final RegExp _emailRegExp = RegExp(
  r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
  caseSensitive: false,
  multiLine: false,
);

final RegExp _mobileRegExp = RegExp(
  r'^[0-9]{10}$',
  caseSensitive: false,
  multiLine: false,
);

class RegisterState extends ChangeNotifier {
  String _name = '';
  String _age = '';
  String _mobile = '';
  String _email = '';
  String _password = '';
  bool _isPasswordVisible = false;
  String _employeeId='';
  String _selectedRoleId='';

  String get name => _name;
  String get age => _age;
  String get mobile => _mobile;
  String get email => _email;
  String get password => _password;
  String get employeeId =>_employeeId;
  String get roleId => _selectedRoleId;
  bool get isPasswordVisible => _isPasswordVisible;

  // Error messages
  String? _nameError;
  String? _ageError;
  String? _mobileError;
  String? _emailError;
  String? _passwordError;
  String? _employeeIdError;
  String? _roleIdError;

  String? get nameError => _nameError;
  String? get ageError => _ageError;
  String? get mobileError => _mobileError;
  String? get emailError => _emailError;
  String? get employeeIdError => _employeeIdError;
  String? get passwordError => _passwordError;
  String? get roleIdError => _roleIdError;

  void setName(String value) {
    _name = value;
    _validateName();
    notifyListeners();
  }

  void setAge(String value) {
    _age = value;
    _validateAge();
    notifyListeners();
  }

  void setMobile(String value) {
    _mobile = value;
    _validateMobile();
    notifyListeners();
  }

  void setEmail(String value) {
    _email = value;
    _validateEmail();
    notifyListeners();
  }

  void setPassword(String value) {
    _password = value;
    _validatePassword();
    notifyListeners();
  }

  void setEmployeeId(String value){
    _employeeId = value;
    _validateEmployeeId();
    notifyListeners();
  }

  
  void setRoleId(String value){
    _selectedRoleId = value;
    _validateRoleId();
    notifyListeners();
  }

  void _validateName() {
    if (_name.isEmpty) {
      _nameError ="Name required";
    } else {
      _nameError = null;
    }
  }
    void _validateRoleId() {
    if (_selectedRoleId.isEmpty) {
      _roleIdError = "Role id required";
    } else {
      _roleIdError = null;
    }
  }

  void _validateAge() {
    if (_age.isEmpty) {
      _ageError = StringsUtil.AGE_REQUIRED_TXT;
    } else {
      _ageError = null;
    }
  }

  void _validateMobile() {
    if (_mobile.isEmpty) {
      _mobileError = StringsUtil.MOBILE_REQUIRED_TXT;
    } else if (!_mobileRegExp.hasMatch(_mobile)) {
      _mobileError = StringsUtil.INVALID_MOBILE_NUM;
    } else {
      _mobileError = null;
    }
  }
  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  void _validateEmail() {
    if (_email.isEmpty) {
      _emailError = StringsUtil.EMAIL_REQUIRED_TXT;
    } else if (!_emailRegExp.hasMatch(_email)) {
      _emailError =StringsUtil.INVALID_EMAIL;
    } else {
      _emailError = null;
    }
  }

   void _validateEmployeeId() {
    if (_employeeId.isEmpty) {
      _employeeIdError = "";
    } else {
      _employeeIdError = null;
    }
  }

  void _validatePassword() {
    if (_password.isEmpty) {
      _passwordError = StringsUtil.PASSWORD_REQUIRED_TXT;
    } else if (_password.length < 6 ) {
      _passwordError =StringsUtil.INVALID_PASSWORD;
    } else {

      _passwordError = null;
    }
  }

  bool get isValid {
    return _nameError == null &&
        _ageError == null &&
        _mobileError == null &&
        _emailError == null &&
        _employeeIdError==null&&
        _roleIdError==null &&
        _passwordError == null;
  }

  void register(BuildContext context,String name,String age,String mobile,String email,String password,String employeeId,String roleId) {
    setName(name);
    setAge(age);
    setMobile(mobile);
    setEmail(email);
    setPassword(password);
    setEmployeeId(employeeId);
    setRoleId(roleId);
    
    if (isValid) {
      Utils.printLog(
          'Registering user with name: $_name, age: $_age, mobile: $_mobile, email: $_email, password: $_password');
    } else {
      Utils.printLog('Registration failed. Please correct the errors.');
    }
  }
}
