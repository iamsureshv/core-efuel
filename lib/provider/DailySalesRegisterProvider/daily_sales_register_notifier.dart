// import 'dart:convert';

// import 'package:efuelsoft/model/create_dsr_api_model.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class SalesRegisterNotifier extends StateNotifier<SalesEntry> {
//   SalesRegisterNotifier() : super(SalesEntry.empty());

//   SalesRegisterValidationState _validationState =
//       SalesRegisterValidationState();

//   SalesRegisterValidationState get validation => _validationState;

//   void validateFields({
//     required String? dip,
//     required String? waterDip,
//     required String? openingStock,
//     required String? receipt,
//   }) {
//     _validationState = SalesRegisterValidationState(
//       dipError: validateDip(dip),
//       waterDipError: validateWaterDip(waterDip),
//       openingStockError: validateOpeningStock(openingStock),
//       receiptError: validateReceipt(receipt),
//     );
//   }

//   void clearError(String field) {
//     switch (field) {
//       case 'dip':
//         _validationState = _validationState.copyWith(dipError: null);
//         break;
//       case 'waterDip':
//         _validationState = _validationState.copyWith(waterDipError: null);
//         break;
//       case 'openingStock':
//         _validationState = _validationState.copyWith(openingStockError: null);
//         break;
//       case 'receipt':
//         _validationState = _validationState.copyWith(receiptError: null);
//         break;
//     }
//   }

//   void setSalesData(Sales salesMap) {
//     state = SalesEntry(
//       sales: salesMap,
//       dipDetails: state?.dipDetails ?? [],
//       stockDetails: state?.stockDetails ?? [],
//     );
//   }

//   void setDipDetails(List<DipDetails> dips) {
//     state = SalesEntry(
//       sales: state.sales,
//       dipDetails: dips,
//       stockDetails: state.stockDetails,
//     );
//   }

//   void setStockDetails(List<StockDetails> stock) {
//     state = SalesEntry(
//       sales: state.sales,
//       dipDetails: state.dipDetails,
//       stockDetails: stock,
//     );
//   }

//   String toJsonForApi() {
//     return jsonEncode(state.toJson());
//   }

//   void reset() {
//     state = SalesEntry.empty();
//   }

//   String? validateDip(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Dip value cannot be empty';
//     }
//     if (double.tryParse(value) == null) {
//       return 'Please enter a valid number';
//     }
//     return null;
//   }

// // Validation for "Water Dip" field
//   String? validateWaterDip(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Water Dip value cannot be empty';
//     }
//     if (double.tryParse(value) == null) {
//       return 'Please enter a valid number';
//     }
//     return null;
//   }

// // Validation for "Opening Stock" field
//   String? validateOpeningStock(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Opening Stock cannot be empty';
//     }
//     if (double.tryParse(value) == null) {
//       return 'Please enter a valid number';
//     }
//     return null;
//   }

// // Validation for "Receipt" field
//   String? validateReceipt(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Receipt cannot be empty';
//     }
//     if (double.tryParse(value) == null) {
//       return 'Please enter a valid number';
//     }
//     return null;
//   }
// }

// final salesRegisterProvider =
//     StateNotifierProvider<SalesRegisterNotifier, SalesEntry>(
//         (ref) => SalesRegisterNotifier());

// class SalesRegisterValidationState {
//   String? dipError;
//   String? waterDipError;
//   String? openingStockError;
//   String? receiptError;

//   SalesRegisterValidationState({
//     this.dipError,
//     this.waterDipError,
//     this.openingStockError,
//     this.receiptError,
//   });

//   bool get hasErrors =>
//       dipError != null ||
//       waterDipError != null ||
//       openingStockError != null ||
//       receiptError != null;

//   SalesRegisterValidationState copyWith({
//     String? dipError,
//     String? waterDipError,
//     String? openingStockError,
//     String? receiptError,
//   }) {
//     return SalesRegisterValidationState(
//       dipError: dipError ?? this.dipError,
//       waterDipError: waterDipError ?? this.waterDipError,
//       openingStockError: openingStockError ?? this.openingStockError,
//       receiptError: receiptError ?? this.receiptError,
//     );
//   }
// }

// final salesRegisterValidationProvider =
//     Provider<SalesRegisterValidationState>((ref) {
//   return ref.watch(salesRegisterProvider.notifier).validation;
// });
