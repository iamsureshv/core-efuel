import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelectedValueNotifier extends StateNotifier<String?> {
  SelectedValueNotifier() : super(null);

  void setSelectedValue(String? value) {
    state = value;
  }
}

final selectedYearProvider = StateNotifierProvider<SelectedValueNotifier, String?>(
  (ref) => SelectedValueNotifier(),
);
 
