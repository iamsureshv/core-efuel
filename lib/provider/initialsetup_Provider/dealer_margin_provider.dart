import 'package:efuelsoft/common/app_imports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DealerMargins {
  final Map<String, String> margins;
  final Map<String, String?> errors;

  DealerMargins({
    Map<String, String>? margins,
    Map<String, String?>? errors,
  })  : margins = margins ?? {},
        errors = errors ?? {};

  DealerMargins copyWith({
    Map<String, String>? margins,
    Map<String, String?>? errors,
  }) {
    return DealerMargins(
      margins: margins ?? this.margins,
      errors: errors ?? this.errors,
    );
  }

  String getMargin(String fuel) => margins[fuel] ?? '';
  String? getError(String fuel) => errors[fuel];

  DealerMargins updateMargin(String fuel, String value) {
    final newMargins = Map<String, String>.from(margins);
    final newErrors = Map<String, String?>.from(errors);
    newMargins[fuel] = value;
    newErrors[fuel] = null; // Clear error on update
    return copyWith(margins: newMargins, errors: newErrors);
  }

  DealerMargins setError(String fuel, String? error) {
    final newErrors = Map<String, String?>.from(errors);
    newErrors[fuel] = error;
    return copyWith(errors: newErrors);
  }

  bool get isValid => margins.values.every((value) => value.trim().isNotEmpty);
}

// class DealerMarginNotifier extends StateNotifier<DealerMargins> {
//   DealerMarginNotifier() : super(DealerMargins());

//   void update(String fuel, String value) {
//     state = state.updateMargin(fuel, value);
//   }

//   void initialize(List<String> fuelTypes) {
//     final updatedMargins = <String, String>{};
//     for (final fuel in fuelTypes) {
//       updatedMargins[fuel] = state.getMargin(fuel);
//     }
//     state = DealerMargins(margins: updatedMargins);
//   }
// }

class DealerMarginNotifier extends StateNotifier<DealerMargins> {
  DealerMarginNotifier() : super(DealerMargins());

  void update(String fuel, String value) {
    state = state.updateMargin(fuel, value);
  }

  void initialize(List<String> fuelTypes) {
    final updatedMargins = <String, String>{};
    final updatedErrors = <String, String?>{};
    for (final fuel in fuelTypes) {
      updatedMargins[fuel] = state.getMargin(fuel);
      updatedErrors[fuel] = null;
    }
    state = DealerMargins(margins: updatedMargins, errors: updatedErrors);
  }

  bool validateAll() {
    bool isValid = true;
    final updatedErrors = <String, String?>{};
    state.margins.forEach((fuel, value) {
      if (value.trim().isEmpty) {
        updatedErrors[fuel] = 'Margin is required';
        isValid = false;
      } else {
        updatedErrors[fuel] = null;
      }
    });

    state = state.copyWith(errors: updatedErrors);
    return isValid;
  }
}

final dealerMarginProvider = StateNotifierProvider<DealerMarginNotifier, DealerMargins>(
  (ref) => DealerMarginNotifier(),
);
