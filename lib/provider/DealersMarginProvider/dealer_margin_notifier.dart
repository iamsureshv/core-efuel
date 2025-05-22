import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';

class AddExpensesState {
  final Map<String, String?> fuelTypeErrors;

  AddExpensesState({required this.fuelTypeErrors});

  AddExpensesState copyWith({Map<String, String?>? fuelTypeErrors}) {
    return AddExpensesState(
      fuelTypeErrors: fuelTypeErrors ?? this.fuelTypeErrors,
    );
  }
}

class AddExpensesNotifier extends StateNotifier<AddExpensesState> {
  AddExpensesNotifier() : super(AddExpensesState(fuelTypeErrors: {}));

  void setFuelTypeAmount(String fuelType, String value) {
    final newErrors = Map<String, String?>.from(state.fuelTypeErrors);

    if (value.isEmpty || double.tryParse(value) == null) {
      newErrors[fuelType] = "Please enter a valid amount";
    } else {
      newErrors.remove(fuelType);
    }

    // Only update state if anything has changed
    if (const MapEquality().equals(newErrors, state.fuelTypeErrors)) return;

    state = state.copyWith(fuelTypeErrors: newErrors);
  }

  // void setFuelTypeAmount(String fuelType, String value) {
  //   final newErrors = Map<String, String?>.from(state.fuelTypeErrors);

  //   if (value.isEmpty || double.tryParse(value) == null) {
  //     newErrors[fuelType] = "Please enter a valid amount";
  //   } else {
  //     if (newErrors.containsKey(fuelType)) {
  //       newErrors.remove(fuelType);
  //     }
  //   }

  //   // Only update state if something actually changed
  //   // if (MapEquality().equals(newErrors, state.fuelTypeErrors)) return;
  //   if (const MapEquality().equals(newErrors, state.fuelTypeErrors)) return;

  //   state = state.copyWith(fuelTypeErrors: newErrors);
  // }

  // void setFuelTypeAmount(String fuelType, String value) {
  //   final errors = {...state.fuelTypeErrors};

  //   if (value.isEmpty || double.tryParse(value) == null) {
  //     errors[fuelType] = "Please enter a valid amount";
  //   } else {
  //     errors.remove(fuelType);
  //   }

  //   state = state.copyWith(fuelTypeErrors: errors);
  // }
}
