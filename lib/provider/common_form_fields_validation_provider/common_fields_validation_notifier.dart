import 'package:efuelsoft/common/app_imports.dart';

/**
 * class LoginState
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * This is the ChangeNotifer of LoginScreen .It will validate the loginScreen fields
 * */
class CommonFieldsValidationNotifier extends ChangeNotifier {
  String _firstField = '';
  String _secondField = '';
  String _thirdField = '';

  String _emailField = '';

  String get firstField => _firstField;
  String get secondField => _secondField;
  String get thirdField => _thirdField;
  String get emailField => _emailField;

  // Error messages
  String? _firstFieldError;
  String? _secondFieldError;
  String? _thirdFieldError;
  String? _emailFieldError;

  String? get firstFieldError => _firstFieldError;
  String? get secondFieldError => _secondFieldError;
  String? get thirdFieldError => _thirdFieldError;

  String? get emailFieldError => _emailFieldError;

  void setfirstField(String value) {
    _firstField = value;
    _validatefirstField();
    notifyListeners();
  }

  void setsecondField(String value) {
    _secondField = value;
    _validatesecondField();
    notifyListeners();
  }

  void setThirdField(String value) {
    _thirdField = value;
    _validateThirdField();
    notifyListeners();
  }

  void setEmailField(String value) {
    _emailField = value;
    _validateEmailField();
    notifyListeners();
  }

  void _validatefirstField() {
    if (_firstField.isEmpty) {
      _firstFieldError = "Required";
    } else {
      _firstFieldError = null;
    }
  }

  void _validatesecondField() {
    if (_secondField.isEmpty) {
      _secondFieldError = "Required";
    } else {
      _secondFieldError = null;
    }
  }

  void _validateThirdField() {
    if (_thirdField.isEmpty) {
      _thirdFieldError = "Required";
    } else {
      _thirdFieldError = null;
    }
  }

  final RegExp _emailRegExp = RegExp(
    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    caseSensitive: false,
    multiLine: false,
  );

  void _validateEmailField() {
    if (_emailField.isEmpty) {
      _emailFieldError = StringsUtil.EMAIL_REQUIRED_TXT;
    } else if (!_emailRegExp.hasMatch(_emailField)) {
      _emailFieldError = StringsUtil.INVALID_EMAIL;
    } else {
      _emailFieldError = null;
    }
  }

  bool get isThreeFiledValid {
    return _firstFieldError == null &&
        _secondFieldError == null &&
        _thirdFieldError == null;
  }

  bool validateThreeFields(BuildContext context, String firstField,
      String secondField, String thirdFields) {
    setfirstField(firstField);
    setsecondField(secondField);
    setThirdField(thirdFields);

    if (isThreeFiledValid) {
      return true;
    } else {
      return false;
    }
  }

  bool get isTwoFiledValid {
    return _firstFieldError == null && _secondFieldError == null;
  }

  bool validateTwoFiels(
      BuildContext context, String firstField, String secondField) {
    setfirstField(firstField);
    setsecondField(secondField);

    if (isTwoFiledValid) {
      return true;
    } else {
      return false;
    }
  }

  bool get isSingleFiledValid {
    return _firstFieldError == null;
  }

  bool validateSingleFiels(BuildContext context, String firstField) {
    setfirstField(firstField);

    if (isSingleFiledValid) {
      return true;
    } else {
      return false;
    }
  }

  bool get isEmailFiledValid {
    return _firstFieldError == null;
  }

  bool validateEmailFiels(BuildContext context, String emailFields) {
    setEmailField(emailFields);

    if (isEmailFiledValid) {
      return true;
    } else {
      return false;
    }
  }
}
