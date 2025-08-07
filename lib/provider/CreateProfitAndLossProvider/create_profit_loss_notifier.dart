import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfitAndLossFormState {
  final String? customerNameNumber;
  final String? customerNameNumberError;
  final String? companyName;
  final String? companyNameError;
  final String? phoneNumber;
  final String? phoneNumberError;

  ProfitAndLossFormState({
    this.customerNameNumber,
    this.customerNameNumberError,
    this.companyName,
    this.companyNameError,
    this.phoneNumber,
    this.phoneNumberError,
  });

  ProfitAndLossFormState copyWith({
    String? customerNameNumber,
    String? customerNameNumberError,
    bool overridecustomerNameError = false,
    String? companyName,
    String? companyNameError,
    bool overrideCompanyNameError = false,
    String? phoneNumber,
    String? phoneNumberError,
    bool overridePhoneError = false,
  }) {
    return ProfitAndLossFormState(
      customerNameNumber: customerNameNumber ?? this.customerNameNumber,
      customerNameNumberError: overridecustomerNameError
          ? customerNameNumberError
          : this.customerNameNumberError,
      companyName: companyName ?? this.companyName,
      companyNameError:
          overrideCompanyNameError ? companyNameError : this.companyNameError,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      phoneNumberError:
          overridePhoneError ? phoneNumberError : this.phoneNumberError,
    );
  }
}

class ProfitAndLossFormNotifier extends StateNotifier<ProfitAndLossFormState> {
  ProfitAndLossFormNotifier() : super(ProfitAndLossFormState());

  bool validateForm({
    required String customerNameNumber,
    required String companyName,
    required String phoneNumber,
  }) {
    bool isValid = true;

    String? customerNameError =
        customerNameNumber.trim().isEmpty ? "Customer name is required" : null;
    String? companyNameError =
        companyName.trim().isEmpty ? "Company name is required" : null;
    String? phoneError =
        phoneNumber.trim().isEmpty ? "Phone number is required" : null;

    if ([
      customerNameError,
      companyNameError,
      phoneError,
    ].any((e) => e != null)) {
      isValid = false;
    }

    state = state.copyWith(
      customerNameNumber: customerNameNumber,
      customerNameNumberError: customerNameError,
      companyName: companyName,
      companyNameError: companyNameError,
      phoneNumber: phoneNumber,
      phoneNumberError: phoneError,
      overridecustomerNameError: true,
      overrideCompanyNameError: true,
      overridePhoneError: true,
    );

    return isValid;
  }

  // === Individual field updaters ===

  void updateCustomerName(String value) {
    final error = value.trim().isEmpty ? "Customer name is required" : null;
    state = state.copyWith(
        customerNameNumber: value,
        overridecustomerNameError: true,
        customerNameNumberError: error);
  }

  void updateCompanyName(String value) {
    final error = value.trim().isEmpty ? "Company name is required" : null;
    state = state.copyWith(
        companyName: value,
        overrideCompanyNameError: true,
        companyNameError: error);
  }

  void updatePhoneNumber(String value) {
    final error = value.trim().isEmpty ? "Phone number is required" : null;
    state = state.copyWith(
        phoneNumber: value, overridePhoneError: true, phoneNumberError: error);
  }
}
