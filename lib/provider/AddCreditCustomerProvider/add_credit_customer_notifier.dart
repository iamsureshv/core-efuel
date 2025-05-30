import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreditCustomerFormState {
  // Customer Information
  final String? customerNameNumber;
  final String? customerNameNumberError;
  final String? companyName;
  final String? companyNameError;

  // New fields
  final String? phoneNumber;
  final String? phoneNumberError;
  final String? address;
  final String? addressError;
  final String? creditLimitAmount;
  final String? creditLimitAmountError;
  final String? startDate;
  final String? startDateError;
  final String? endDate;
  final String? endDateError;
  final String? repaymentType;
  final String? repaymentTypeError;
  final String? interestRate;
  final String? interestRateError;

  // Vehicle list
  final List<String?> vehicleNumberErrors;
  final List<String?> tankCapacityErrors;
  final List<String?> fuelTypeErrors;
  final List<String?> vehicleTypeErrors;

  CreditCustomerFormState({
    this.customerNameNumber,
    this.customerNameNumberError,
    this.companyName,
    this.companyNameError,
    this.phoneNumber,
    this.phoneNumberError,
    this.address,
    this.addressError,
    this.creditLimitAmount,
    this.creditLimitAmountError,
    this.startDate,
    this.startDateError,
    this.endDate,
    this.endDateError,
    this.repaymentType,
    this.repaymentTypeError,
    this.interestRate,
    this.interestRateError,
    this.vehicleNumberErrors = const [],
    this.tankCapacityErrors = const [],
    this.fuelTypeErrors = const [],
    this.vehicleTypeErrors = const [],
  });

  CreditCustomerFormState copyWith({
    String? customerNameNumber,
    String? customerNameNumberError,
    bool overrideCustomerNameNumberError = false,
    String? companyName,
    String? companyNameError,
    bool overrideCompanyNameError = false,
    String? phoneNumber,
    String? phoneNumberError,
    bool overridePhoneNumberError = false,
    String? address,
    String? addressError,
    bool overrideAddressError = false,
    String? creditLimitAmount,
    String? creditLimitAmountError,
    bool overrideCreditLimitAmountError = false,
    String? startDate,
    String? startDateError,
    bool overrideStartDateError = false,
    String? endDate,
    String? endDateError,
    bool overrideEndDateError = false,
    String? repaymentType,
    String? repaymentTypeError,
    bool overrideRepaymentTypeError = false,
    String? interestRate,
    String? interestRateError,
    bool overrideInterestRateError = false,
    List<String?>? vehicleNumberErrors,
    bool overrideVehicleNumberErrors = false,
    List<String?>? fuelTypeErrors,
    bool overrideFuelTypeErrors = false,
    List<String?>? tankCapacityErrors,
    bool overrideTankCapacityErrors = false,
    List<String?>? vehicleTypeErrors,
    bool overrideVehicleTypeErrors = false,
  }) {
    return CreditCustomerFormState(
      customerNameNumber: customerNameNumber ?? this.customerNameNumber,
      customerNameNumberError: overrideCustomerNameNumberError
          ? customerNameNumberError
          : this.customerNameNumberError,
      companyName: companyName ?? this.companyName,
      companyNameError:
          overrideCompanyNameError ? companyNameError : this.companyNameError,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      phoneNumberError:
          overridePhoneNumberError ? phoneNumberError : this.phoneNumberError,
      address: address ?? this.address,
      addressError: overrideAddressError ? addressError : this.addressError,
      creditLimitAmount: creditLimitAmount ?? this.creditLimitAmount,
      creditLimitAmountError: overrideCreditLimitAmountError
          ? creditLimitAmountError
          : this.creditLimitAmountError,
      startDate: startDate ?? this.startDate,
      startDateError:
          overrideStartDateError ? startDateError : this.startDateError,
      endDate: endDate ?? this.endDate,
      endDateError: overrideEndDateError ? endDateError : this.endDateError,
      repaymentType: repaymentType ?? this.repaymentType,
      repaymentTypeError: overrideRepaymentTypeError
          ? repaymentTypeError
          : this.repaymentTypeError,
      interestRate: interestRate ?? this.interestRate,
      interestRateError: overrideInterestRateError
          ? interestRateError
          : this.interestRateError,
      vehicleNumberErrors: overrideVehicleNumberErrors
          ? vehicleNumberErrors ?? []
          : this.vehicleNumberErrors,
      fuelTypeErrors:
          overrideFuelTypeErrors ? fuelTypeErrors ?? [] : this.fuelTypeErrors,
      tankCapacityErrors: overrideTankCapacityErrors
          ? tankCapacityErrors ?? []
          : this.tankCapacityErrors,
      vehicleTypeErrors: overrideVehicleTypeErrors
          ? vehicleTypeErrors ?? []
          : this.vehicleTypeErrors,
    );
  }
}

class CreditCustomerFormNotifier
    extends StateNotifier<CreditCustomerFormState> {
  CreditCustomerFormNotifier() : super(CreditCustomerFormState());

  bool validateForm({
    required String customerNameNumber,
    required String companyName,
    required String phoneNumber,
    required String address,
    required String creditLimitAmount,
    required String startDate,
    required String endDate,
    required String repaymentType,
    required String interestRate,
    required List<String?> vehicleType,
    required List<TextEditingController> vehicleControllers,
    required List<String?> fuelTypes,
    required List<TextEditingController> tankCapacityControllers,
  }) {
    bool isValid = true;

    String? customerNameError =
        customerNameNumber.trim().isEmpty ? "Customer name is required" : null;
    String? companyNameError =
        companyName.trim().isEmpty ? "Company name is required" : null;
    String? phoneError =
        phoneNumber.trim().isEmpty ? "Phone number is required" : null;
    String? addressError =
        address.trim().isEmpty ? "Address is required" : null;
    String? creditLimitError =
        creditLimitAmount.trim().isEmpty ? "Credit limit is required" : null;
    String? startDateError =
        startDate.trim().isEmpty ? "Start date is required" : null;
    String? endDateError =
        endDate.trim().isEmpty ? "End date is required" : null;
    String? repaymentError =
        repaymentType.trim().isEmpty ? "Repayment type is required" : null;
    String? interestRateError =
        interestRate.trim().isEmpty ? "Interest rate is required" : null;

    final vehicleErrors = <String?>[];
    final vehicleTypeErrors = <String?>[];
    final tankCapacityErrors = <String?>[];
    final fuelTypeErrors = <String?>[];

    for (int i = 0; i < vehicleControllers.length; i++) {
      final vehicle = vehicleControllers[i].text;
      final fuel = fuelTypes[i];
      final type = vehicleType[i];
      final tankCapacity = tankCapacityControllers[i].text;

      vehicleErrors.add(vehicle.isEmpty ? "Vehicle number required" : null);
      fuelTypeErrors
          .add(fuel == null || fuel.isEmpty ? "Fuel type required" : null);
      vehicleTypeErrors
          .add(type == null || type.isEmpty ? "Vehicle type required" : null);
      tankCapacityErrors
          .add(tankCapacity.isEmpty ? "Tank capacity required" : null);

      if (vehicle.isEmpty ||
          fuel == null ||
          fuel.isEmpty ||
          type == null ||
          type.isEmpty ||
          tankCapacity.isEmpty) {
        isValid = false;
      }
    }

    if ([
      customerNameError,
      companyNameError,
      phoneError,
      addressError,
      creditLimitError,
      startDateError,
      endDateError,
      repaymentError,
      interestRateError
    ].any((e) => e != null)) {
      isValid = false;
    }

    // state = state.copyWith(
    //   customerNameNumber: customerNameNumber,
    //   customerNameNumberError: customerNameError,
    //   companyName: companyName,
    //   companyNameError: companyNameError,
    //   phoneNumber: phoneNumber,
    //   phoneNumberError: phoneError,
    //   address: address,
    //   addressError: addressError,
    //   creditLimitAmount: creditLimitAmount,
    //   creditLimitAmountError: creditLimitError,
    //   startDate: startDate,
    //   startDateError: startDateError,
    //   endDate: endDate,
    //   endDateError: endDateError,
    //   repaymentType: repaymentType,
    //   repaymentTypeError: repaymentError,
    //   interestRate: interestRate,
    //   interestRateError: interestRateError,
    //   vehicleNumberErrors: vehicleErrors,
    //   tankCapacityErrors: tankCapacityErrors,
    //   fuelTypeErrors: fuelTypeErrors,
    //   vehicleTypeErrors: vehicleTypeErrors,
    //   overrideCustomerNameNumberError: true,
    //   overrideCompanyNameError: true,
    //   overrideVehicleNumberErrors: true,
    //   overrideFuelTypeErrors: true,
    //   overrideTankCapacityErrors: true,
    //   overrideVehicleTypeErrors: true,
    // );

    state = state.copyWith(
      customerNameNumber: customerNameNumber,
      customerNameNumberError: customerNameError,
      companyName: companyName,
      companyNameError: companyNameError,
      phoneNumber: phoneNumber,
      phoneNumberError: phoneError,
      address: address,
      addressError: addressError,
      creditLimitAmount: creditLimitAmount,
      creditLimitAmountError: creditLimitError,
      startDate: startDate,
      startDateError: startDateError,
      endDate: endDate,
      endDateError: endDateError,
      repaymentType: repaymentType,
      repaymentTypeError: repaymentError,
      interestRate: interestRate,
      interestRateError: interestRateError,
      vehicleNumberErrors: vehicleErrors,
      tankCapacityErrors: tankCapacityErrors,
      fuelTypeErrors: fuelTypeErrors,
      vehicleTypeErrors: vehicleTypeErrors,

      // Override flags for all error fields
      overrideCustomerNameNumberError: true,
      overrideCompanyNameError: true,
      overridePhoneNumberError: true,
      overrideAddressError: true,
      overrideCreditLimitAmountError: true,
      overrideStartDateError: true,
      overrideEndDateError: true,
      overrideRepaymentTypeError: true,
      overrideInterestRateError: true,
      overrideVehicleNumberErrors: true,
      overrideTankCapacityErrors: true,
      overrideFuelTypeErrors: true,
      overrideVehicleTypeErrors: true,
    );

    return isValid;
  }

  // === Individual field updaters ===

  // void updateCustomerName(String value) {
  //   final error = value.trim().isEmpty ? "Customer name is required" : null;
  //   state = state.copyWith(
  //       customerNameNumber: value,
  //       overridecustomerNameError: true,
  //       customerNameNumberError: error);
  // }

  // void updateCompanyName(String value) {
  //   final error = value.trim().isEmpty ? "Company name is required" : null;
  //   state = state.copyWith(
  //       companyName: value,
  //       overrideCompanyNameError: true,
  //       companyNameError: error);
  // }

  // void updatePhoneNumber(String value) {
  //   final error = value.trim().isEmpty ? "Phone number is required" : null;
  //   state = state.copyWith(
  //       phoneNumber: value, overrideP: true, phoneNumberError: error);
  // }

  // void updateAddress(String value) {
  //   final error = value.trim().isEmpty ? "Address is required" : null;
  //   state = state.copyWith(
  //     address: value,
  //     overrideCompanyNameError: true,
  //     addressError: error,
  //   );
  // }

  // void updateCreditLimitAmount(String value) {
  //   final error =
  //       value.trim().isEmpty ? "Credit limit amount is required" : null;
  //   state = state.copyWith(
  //       creditLimitAmount: value,
  //       overrideCompanyNameError: true,
  //       creditLimitAmountError: error);
  // }

  // void updateStartDate(String value) {
  //   final error = value.trim().isEmpty ? "Start date is required" : null;
  //   state = state.copyWith(
  //       startDate: value,
  //       overrideCompanyNameError: true,
  //       startDateError: error);
  // }

  // void updateEndDate(String value) {
  //   final error = value.trim().isEmpty ? "End date is required" : null;
  //   state = state.copyWith(
  //       endDate: value, overrideCompanyNameError: true, endDateError: error);
  // }

  // void updateRepaymentType(String value) {
  //   final error = value.trim().isEmpty ? "Repayment type is required" : null;
  //   state = state.copyWith(
  //       repaymentType: value,
  //       overrideCompanyNameError: true,
  //       repaymentTypeError: error);
  // }

  // void updateInterestRate(String value) {
  //   final error = value.trim().isEmpty ? "Interest rate is required" : null;
  //   state = state.copyWith(
  //       interestRate: value,
  //       overrideCompanyNameError: true,
  //       interestRateError: error);
  // }

  // // === List of field updaters ===

  // void updateVehicleNumberAt(int index, String value) {
  //   final errors = [...state.vehicleNumberErrors];
  //   if (index >= errors.length) {
  //     errors.length = index + 1;
  //   }
  //   errors[index] = value.trim().isEmpty ? "Vehicle number required" : null;

  //   state = state.copyWith(
  //     vehicleNumberErrors: errors,
  //     overridevehicleErrors: true,
  //   );
  // }

  // void updateFuelTypeAt(int index, String? value) {
  //   final updatedErrors = List<String?>.from(state.fuelTypeErrors);

  //   // Ensure the list has the required length
  //   if (updatedErrors.length <= index) {
  //     updatedErrors.length = index + 1;
  //   }

  //   // Set the error message if the value is null or empty
  //   updatedErrors[index] =
  //       value == null || value.trim().isEmpty ? "Fuel type required" : null;

  //   // Update state
  //   state = state.copyWith(
  //     fuelTypeErrors: updatedErrors,
  //     overrideFuelErrors: true,
  //   );
  // }

  // void updateTankCapacityAt(int index, String value) {
  //   final errors = [...state.tankCapacityErrors];
  //   if (index >= errors.length) {
  //     errors.length = index + 1;
  //   }
  //   errors[index] = value.trim().isEmpty ? "Tank capacity required" : null;

  //   state = state.copyWith(
  //     tankCapacityErrors: errors,
  //     overrideTankCapacityErrors: true,
  //   );
  // }

  // void updateVehicleTypeAt(int index, String? value) {
  //   final errors = [...state.vehicleTypeErrors];
  //   if (index >= errors.length) {
  //     errors.length = index + 1;
  //   }
  //   errors[index] =
  //       value == null || value.trim().isEmpty ? "Vehicle type required" : null;

  //   state = state.copyWith(
  //     vehicleTypeErrors: errors,
  //     overrideVehicleTypeErrors: true,
  //   );
  // }
  void updateCustomerName(String value) {
    final error = value.trim().isEmpty ? "Customer name is required" : null;
    state = state.copyWith(
      customerNameNumber: value,
      customerNameNumberError: error,
      overrideCustomerNameNumberError: true,
    );
  }

  void updateCompanyName(String value) {
    final error = value.trim().isEmpty ? "Company name is required" : null;
    state = state.copyWith(
      companyName: value,
      companyNameError: error,
      overrideCompanyNameError: true,
    );
  }

  void updatePhoneNumber(String value) {
    final error = value.trim().isEmpty ? "Phone number is required" : null;
    state = state.copyWith(
      phoneNumber: value,
      phoneNumberError: error,
      overridePhoneNumberError: true,
    );
  }

  void updateAddress(String value) {
    final error = value.trim().isEmpty ? "Address is required" : null;
    state = state.copyWith(
      address: value,
      addressError: error,
      overrideAddressError: true,
    );
  }

  void updateCreditLimitAmount(String value) {
    final error =
        value.trim().isEmpty ? "Credit limit amount is required" : null;
    state = state.copyWith(
      creditLimitAmount: value,
      creditLimitAmountError: error,
      overrideCreditLimitAmountError: true,
    );
  }

  void updateStartDate(String value) {
    final error = value.trim().isEmpty ? "Start date is required" : null;
    state = state.copyWith(
      startDate: value,
      startDateError: error,
      overrideStartDateError: true,
    );
  }

  void updateEndDate(String value) {
    final error = value.trim().isEmpty ? "End date is required" : null;
    state = state.copyWith(
      endDate: value,
      endDateError: error,
      overrideEndDateError: true,
    );
  }

  void updateRepaymentType(String value) {
    final error = value.trim().isEmpty ? "Repayment type is required" : null;
    state = state.copyWith(
      repaymentType: value,
      repaymentTypeError: error,
      overrideRepaymentTypeError: true,
    );
  }

  void updateInterestRate(String value) {
    final error = value.trim().isEmpty ? "Interest rate is required" : null;
    state = state.copyWith(
      interestRate: value,
      interestRateError: error,
      overrideInterestRateError: true,
    );
  }

  void updateVehicleNumberAt(int index, String value) {
    final errors = [...state.vehicleNumberErrors];
    if (index >= errors.length) {
      errors.length = index + 1;
    }
    errors[index] = value.trim().isEmpty ? "Vehicle number required" : null;

    state = state.copyWith(
      vehicleNumberErrors: errors,
      overrideVehicleNumberErrors: true,
    );
  }

  void updateFuelTypeAt(int index, String? value) {
    final updatedErrors = List<String?>.from(state.fuelTypeErrors);

    if (updatedErrors.length <= index) {
      updatedErrors.length = index + 1;
    }

    updatedErrors[index] =
        value == null || value.trim().isEmpty ? "Fuel type required" : null;

    state = state.copyWith(
      fuelTypeErrors: updatedErrors,
      overrideFuelTypeErrors: true,
    );
  }

  void updateTankCapacityAt(int index, String value) {
    final errors = [...state.tankCapacityErrors];
    if (index >= errors.length) {
      errors.length = index + 1;
    }
    errors[index] = value.trim().isEmpty ? "Tank capacity required" : null;

    state = state.copyWith(
      tankCapacityErrors: errors,
      overrideTankCapacityErrors: true,
    );
  }

  void updateVehicleTypeAt(int index, String? value) {
    final errors = [...state.vehicleTypeErrors];
    if (index >= errors.length) {
      errors.length = index + 1;
    }
    errors[index] =
        value == null || value.trim().isEmpty ? "Vehicle type required" : null;

    state = state.copyWith(
      vehicleTypeErrors: errors,
      overrideVehicleTypeErrors: true,
    );
  }
}
