import 'package:efuelsoft/provider/AddCreditCustomerProvider/add_credit_customer_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final addCreditCustomerFormProvider =
    StateNotifierProvider<CreditCustomerFormNotifier, CreditCustomerFormState>(
  (ref) => CreditCustomerFormNotifier(),
);
