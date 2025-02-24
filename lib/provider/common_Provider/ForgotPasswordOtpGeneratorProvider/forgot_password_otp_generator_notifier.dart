import 'package:flutter/material.dart';
import 'package:efuelsoft/utility/utils.dart';
import '../../../utility/strings_utility.dart';

/**
 * class ForgotPasswordNotifier
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * This is the ChangeNotifier of LoginScreen. It will validate the LoginScreen fields.
 * */

final RegExp _emailRegExp = RegExp(
  r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
  caseSensitive: false,
  multiLine: false,
);

class ForgotPasswordNotifierState extends ChangeNotifier {
  String _password = '';
  String _email = '';
  String _confirmPassword = '';
  int _otp = 0;
  bool _isPasswordVisible = false;

  String get password => _password;
  String get email => _email;
  String get confirmPassword => _confirmPassword;
  int get otp => _otp;
  bool get isPasswordVisible => _isPasswordVisible;

  // Error messages
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _otpError;

  String? get emailError => _emailError;
  String? get passwordError => _passwordError;
  String? get confirmPasswordError => _confirmPasswordError;
  String? get otpError => _otpError;

  // Email validation
  void setEmail(String value) {
    _email = value;
    _validateEmail();
    notifyListeners();
  }

  void _validateEmail() {
    if (_email.isEmpty) {
      _emailError = StringsUtil.EMAIL_REQUIRED_TXT;
    } else if (!_emailRegExp.hasMatch(_email)) {
      _emailError = StringsUtil.INVALID_EMAIL;
    } else {
      _emailError = null;
    }
  }

  // Password validation
  void setPassword(String value) {
    _password = value;
    _validatePassword();
    notifyListeners();
  }

  void _validatePassword() {
    if (_password.isEmpty) {
      _passwordError = StringsUtil.PASSWORD_REQUIRED_TXT;
    } else if (_password.length < 6) {
      _passwordError = StringsUtil.PASSWORD_TOO_SHORT;
    } else {
      _passwordError = null;
    }
  }

  // Confirm password validation
  void setConfirmPassword(String value) {
    _confirmPassword = value;
    _validateConfirmPassword();
    notifyListeners();
  }

  void _validateConfirmPassword() {
    if (_confirmPassword.isEmpty) {
      _confirmPasswordError = StringsUtil.CONFIRM_PASSWORD_REQUIRED_TXT;
    } else if (_confirmPassword != _password) {
      _confirmPasswordError = StringsUtil.PASSWORDS_DO_NOT_MATCH;
    } else {
      _confirmPasswordError = null;
    }
  }

  // OTP validation
  void setOtp(int value) {
    _otp = value;
    _validateOtp();
    notifyListeners();
  }

  void _validateOtp() {
    if (_otp == 0) { 
      _otpError = StringsUtil.OTP_REQUIRED_TXT;
    } else if(_otp<6){
      _otpError = StringsUtil.OTP_SHOULD_BE_PROPER;
    }
    
    else {
      _otpError = null;
    }
  }

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  bool get isValid {
    return _emailError == null && _passwordError == null && _confirmPasswordError == null && _otpError == null;
  }

  bool forgotPasswordGenerator(BuildContext context, String email,) {
    setEmail(email);
    // setPassword(password);
    // setConfirmPassword(confirmPassword);
    // setOtp(otp);

    if (isValid) {
      return true;
      Utils.printLog('Processing forgot password for email: $email');
    } else {
      return false;
      Utils.printLog('Forgot password failed. Please correct the errors.');
    }
  }

  bool forgotPasswordOtp(BuildContext context, int otp) {

    setOtp(otp);

    if (isValid) {
      return true;
      Utils.printLog('Processing forgot password for email: $email');
    } else {
      return false;
      Utils.printLog('Forgot password failed. Please correct the errors.');
    }
  }

  bool forgotPassword(BuildContext context, String password, String confirmPassword) {
  
    setPassword(password);
    setConfirmPassword(confirmPassword);
 

    if (isValid) {
      return true;
      Utils.printLog('Processing forgot password for email: $email');
    } else {
      return false;
      Utils.printLog('Forgot password failed. Please correct the errors.');
    }
  }
}
