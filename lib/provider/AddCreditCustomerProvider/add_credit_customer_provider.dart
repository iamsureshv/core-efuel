import 'package:efuelsoft/common/app_imports.dart';

final addCreditCustomerFormProvider =
    StateNotifierProvider<CreditCustomerFormNotifier, CreditCustomerFormState>(
  (ref) => CreditCustomerFormNotifier(),
);
