import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import '../../../utility/strings_utility.dart';

/**
 * class LoginState
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * This is the ChangeNotifer of LoginScreen .It will validate the loginScreen fields
 * */
class CommonFieldsValidationNotifier extends ChangeNotifier {
  String _name = '';
  String _password = '';
  bool _isPasswordVisible = false;

  String get name => _name;
  String get password => _password;
  bool get isPasswordVisible => _isPasswordVisible;

  // Error messages
  String? _nameError;
  String? _passwordError;

  String? get nameError => _nameError;
  String? get passwordError => _passwordError;

  void setName(String value) {
    _name = value;
    _validateName();
    notifyListeners();
  }

  void setPassword(String value) {
    _password = value;
    _validatePassword();
    notifyListeners();
  }

  void _validateName() {
    if (_name.isEmpty) {
      _nameError = "User name required ";
    } else {
      _nameError = null;
    }
  }

  void _validatePassword() {
    if (_password.isEmpty) {
      _passwordError = StringsUtil.PASSWORD_REQUIRED_TXT;
    } else if (password.length < 6) {
      _passwordError = StringsUtil.INVALID_PASSWORD;
    } else {
      _passwordError = null;
    }
  }

  bool get isValid {
    return _nameError == null && _passwordError == null;
  }

  void login(BuildContext context, String name, String password) {
    setName(name);
    setPassword(password);

    if (isValid) {
      Utils.printLog('Registering user with email: $name, password: $password');
    } else {
      Utils.printLog('Registration failed. Please correct the errors.');
    }
  }

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }
}
