// import 'package:flutter/material.dart';

// import '../../utility/strings_utility.dart';

// final RegExp _emailRegExp = RegExp(
//   r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
//   caseSensitive: false,
//   multiLine: false,
// );

// /**
//  * class LoginState
//  * Created On 12th June 2024
//  * Copy right @Ksnalabs
//  * This is the ChangeNotifer of LoginScreen .It will validate the loginScreen fields
//  * */
// class LoginState extends ChangeNotifier {
//   String _name = '';
//   String _email = '';
//   String _password = '';
//   int _selectedRadio = 1; // Initial selected value
//   String _radioButtonName = "Nurse";
//   String get name => _name;
//   String get email => _email;

//   String get password => _password;
//   String get radioButtonName => _radioButtonName;
//   int get selectedRadio => _selectedRadio;

//   // Error messages
//   String? _nameError;
//   String? _emailError;
//   String? _passwordError;

//   String? get nameError => _nameError;
//   String? get emailError => _emailError;
//   String? get passwordError => _passwordError;

//   void setName(String value) {
//     _name = value;
//     _validateName();
//     notifyListeners();
//   }

//   // Email validation
//   void setEmail(String value) {
//     _email = value;
//     _validateEmail();
//     notifyListeners();
//   }

//   void _validateEmail() {
//     if (_email.isEmpty) {
//       _emailError = StringsUtil.EMAIL_REQUIRED_TXT;
//     } else if (!_emailRegExp.hasMatch(_email)) {
//       _emailError = StringsUtil.INVALID_EMAIL;
//     } else {
//       _emailError = null;
//     }
//   }

//   void setPassword(String value) {
//     _password = value;
//     _validatePassword();
//     notifyListeners();
//   }

//   void setSelectedRadio(int value, String name) {
//     _selectedRadio = value;
//     _radioButtonName = name;
//     notifyListeners();
//   }

//   void _validateName() {
//     if (_name.isEmpty) {
//       _nameError = "Name is required";
//     } else {
//       _nameError = null;
//     }
//   }

//   void _validatePassword() {
//     if (_password.isEmpty) {
//       _passwordError = StringsUtil.PASSWORD_REQUIRED_TXT;
//     } else if (password.length < 6) {
//       _passwordError = StringsUtil.INVALID_PASSWORD;
//     } else {
//       _passwordError = null;
//     }
//   }

//   bool get isValid {
//     return _nameError == null && _passwordError == null;
//   }

//   bool login(BuildContext context, String email, String password) {
//     setEmail(email);
//     setPassword(password);

//     if (isValid) {
//       return true;
//     } else {
//       return false;
//     }
//   }
// }
