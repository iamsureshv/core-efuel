import 'package:flutter_riverpod/flutter_riverpod.dart';

class DealerMargins {
  final Map<String, String> margins;

  DealerMargins({Map<String, String>? margins}) : margins = margins ?? {};

  DealerMargins copyWith({Map<String, String>? margins}) {
    return DealerMargins(
      margins: margins ?? this.margins,
    );
  }

  String getMargin(String fuel) => margins[fuel] ?? '';

  DealerMargins updateMargin(String fuel, String value) {
    final newMargins = Map<String, String>.from(margins);
    newMargins[fuel] = value;
    return copyWith(margins: newMargins);
  }
}

class DealerMarginNotifier extends StateNotifier<DealerMargins> {
  DealerMarginNotifier() : super(DealerMargins());

  void update(String fuel, String value) {
    state = state.updateMargin(fuel, value);
  }
}

final dealerMarginProvider = StateNotifierProvider<DealerMarginNotifier, DealerMargins>(
  (ref) => DealerMarginNotifier(),
);
