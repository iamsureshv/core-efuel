import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddNonFuelPurchaseFormState {
  final String? serialNumber;
  final String? serialNumberError;

  final List<String?> categoryTypeErrors;
  final List<String?> nozzleNumberErrors;
  final List<String?> fuelTypeErrors;
  final List<String?> brandErrors;

  // Product field errors
  final List<String?> productCategoryErrors;
  final List<String?> productTypeErrors;
  final List<String?> productNameErrors;
  final List<String?> productPriceErrors;
  final List<String?> productQuantityErrors;

  AddNonFuelPurchaseFormState({
    this.serialNumber,
    this.serialNumberError,
    this.categoryTypeErrors = const [],
    this.nozzleNumberErrors = const [],
    this.fuelTypeErrors = const [],
    this.brandErrors = const [],
    this.productCategoryErrors = const [],
    this.productTypeErrors = const [],
    this.productNameErrors = const [],
    this.productPriceErrors = const [],
    this.productQuantityErrors = const [],
  });

  AddNonFuelPurchaseFormState copyWith({
    String? serialNumber,
    String? serialNumberError,
    List<String?>? fuelTypeErrors,
    List<String?>? nozzleNumberErrors,
    List<String?>? categoryTypeErrors,
    List<String?>? brandErrors,
    List<String?>? productCategoryErrors,
    List<String?>? productTypeErrors,
    List<String?>? productNameErrors,
    List<String?>? productPriceErrors,
    List<String?>? productQuantityErrors,
    bool overrideSerialError = false,
    bool overrideNozzleErrors = false,
    bool overrideFuelErrors = false,
    bool overridecategoryTypeErrors = false,
    bool overrideBrandErrors = false,
    bool overrideProductCategoryErrors = false,
    bool overrideProductTypeErrors = false,
    bool overrideProductNameErrors = false,
    bool overrideProductPriceErrors = false,
    bool overrideProductQuantityErrors = false,
  }) {
    return AddNonFuelPurchaseFormState(
      serialNumber: serialNumber ?? this.serialNumber,
      serialNumberError:
          overrideSerialError ? serialNumberError : this.serialNumberError,
      nozzleNumberErrors: overrideNozzleErrors
          ? nozzleNumberErrors ?? []
          : this.nozzleNumberErrors,
      categoryTypeErrors: overridecategoryTypeErrors
          ? categoryTypeErrors ?? []
          : this.categoryTypeErrors,
      fuelTypeErrors:
          overrideFuelErrors ? fuelTypeErrors ?? [] : this.fuelTypeErrors,
      brandErrors: overrideBrandErrors ? brandErrors ?? [] : this.brandErrors,
      productCategoryErrors: overrideProductCategoryErrors
          ? productCategoryErrors ?? []
          : this.productCategoryErrors,
      productTypeErrors: overrideProductTypeErrors
          ? productTypeErrors ?? []
          : this.productTypeErrors,
      productNameErrors: overrideProductNameErrors
          ? productNameErrors ?? []
          : this.productNameErrors,
      productPriceErrors: overrideProductPriceErrors
          ? productPriceErrors ?? []
          : this.productPriceErrors,
      productQuantityErrors: overrideProductQuantityErrors
          ? productQuantityErrors ?? []
          : this.productQuantityErrors,
    );
  }
}

class AddNonFuelPurchaseFormNotifier
    extends StateNotifier<AddNonFuelPurchaseFormState> {
  AddNonFuelPurchaseFormNotifier() : super(AddNonFuelPurchaseFormState());

  // General method to update product fields
  void updateProductFieldAt({
    required int index,
    required String field,
    required dynamic value,
  }) {
    final updatedCategoryErrors =
        List<String?>.from(state.productCategoryErrors);
    final updatedTypeErrors = List<String?>.from(state.productTypeErrors);
    final updatedNameErrors = List<String?>.from(state.productNameErrors);
    final updatedPriceErrors = List<String?>.from(state.productPriceErrors);
    final updatedQuantityErrors =
        List<String?>.from(state.productQuantityErrors);

    // Ensure the list is long enough for the index
    while (updatedCategoryErrors.length <= index) {
      updatedCategoryErrors.add(null);
    }
    while (updatedTypeErrors.length <= index) {
      updatedTypeErrors.add(null);
    }
    while (updatedNameErrors.length <= index) {
      updatedNameErrors.add(null);
    }
    while (updatedPriceErrors.length <= index) {
      updatedPriceErrors.add(null);
    }
    while (updatedQuantityErrors.length <= index) {
      updatedQuantityErrors.add(null);
    }

    // Update the respective field
    switch (field) {
      case 'productCategory':
        updatedCategoryErrors[index] =
            value.trim().isEmpty ? 'Product category is required' : null;
        break;
      case 'productType':
        updatedTypeErrors[index] =
            value.trim().isEmpty ? 'Product type is required' : null;
        break;
      case 'productName':
        updatedNameErrors[index] =
            value.trim().isEmpty ? 'Product name is required' : null;
        break;
      case 'productPrice':
        final parsedPrice = double.tryParse(value.toString());
        updatedPriceErrors[index] = (parsedPrice == null || parsedPrice <= 0)
            ? 'Price must be greater than zero'
            : null;
        break;

      case 'productQuantity':
        final parsedQuantity = double.tryParse(value.toString());
        updatedQuantityErrors[index] =
            (parsedQuantity == null || parsedQuantity <= 0)
                ? 'Quantity must be greater than zero'
                : null;
        break;
    }

    // Update the state
    state = state.copyWith(
      productCategoryErrors: updatedCategoryErrors,
      productTypeErrors: updatedTypeErrors,
      productNameErrors: updatedNameErrors,
      productPriceErrors: updatedPriceErrors,
      productQuantityErrors: updatedQuantityErrors,
      overrideProductCategoryErrors: true,
      overrideProductTypeErrors: true,
      overrideProductNameErrors: true,
      overrideProductPriceErrors: true,
      overrideProductQuantityErrors: true,
    );
  }
}


// class AddNonFuelPurchaseFormNotifier
//     extends StateNotifier<AddNonFuelPurchaseFormState> {
//   AddNonFuelPurchaseFormNotifier() : super(AddNonFuelPurchaseFormState());

//   // Product Validation Method
//   bool validateProducts(List<Map<String, dynamic>> products) {
//     bool isValid = true;

//     final categoryErrors = <String?>[];
//     final typeErrors = <String?>[];
//     final nameErrors = <String?>[];
//     final priceErrors = <String?>[];
//     final quantityErrors = <String?>[];

//     for (final product in products) {
//       final category = product['productCategory']?.toString() ?? '';
//       final type = product['productType']?.toString() ?? '';
//       final name = product['productName']?.toString() ?? '';
//       final price = product['price'];
//       final quantity = product['uomQuantity'];

//       categoryErrors.add(category.isEmpty ? 'Category is required' : null);
//       typeErrors.add(type.isEmpty ? 'Type is required' : null);
//       nameErrors.add(name.isEmpty ? 'Name is required' : null);
//       priceErrors
//           .add((price == null || price <= 0) ? 'Enter valid price' : null);
//       quantityErrors.add(
//           (quantity == null || quantity <= 0) ? 'Enter valid quantity' : null);

//       if (category.isEmpty ||
//           type.isEmpty ||
//           name.isEmpty ||
//           price == null ||
//           quantity == null ||
//           price <= 0 ||
//           quantity <= 0) {
//         isValid = false;
//       }
//     }

//     state = state.copyWith(
//       productCategoryErrors: categoryErrors,
//       productTypeErrors: typeErrors,
//       productNameErrors: nameErrors,
//       productPriceErrors: priceErrors,
//       productQuantityErrors: quantityErrors,
//       overrideProductCategoryErrors: true,
//       overrideProductTypeErrors: true,
//       overrideProductNameErrors: true,
//       overrideProductPriceErrors: true,
//       overrideProductQuantityErrors: true,
//     );

//     return isValid;
//   }
// }
