import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelectedValueNotifier extends StateNotifier<String?> {
  SelectedValueNotifier() : super(null);

  void setSelectedValue(String? value) {
    state = value;
  }
}

// time slot provider
final selectedTimeSlotNotifer =
    StateNotifierProvider<SelectedValueNotifier, String?>((ref) {
  final notifier = SelectedValueNotifier();

  // Perform cleanup or log when the provider is disposed
  ref.onDispose(() {
    print("Selected Role Provider disposed");
    // Additional cleanup logic can go here
  });

  return notifier;
});

// Role dropdown selected value provider with onDispose
final selectedstaffNotifer =
    StateNotifierProvider<SelectedValueNotifier, String?>((ref) {
  final notifier = SelectedValueNotifier();

  // Perform cleanup or log when the provider is disposed
  ref.onDispose(() {
    print("Selected Role Provider disposed");
    // Additional cleanup logic can go here
  });

  return notifier;
});

final selectedclassNotifer =
    StateNotifierProvider<SelectedValueNotifier, String?>((ref) {
  final notifier = SelectedValueNotifier();

  // Perform cleanup or log when the provider is disposed
  ref.onDispose(() {
    print("Selected Role Provider disposed");
    // Additional cleanup logic can go here
  });

  return notifier;
});

final selectedYearProvider = StateNotifierProvider<SelectedValueNotifier, String?>(
  (ref) => SelectedValueNotifier(),
);

final selectedsectionNotifer =
    StateNotifierProvider<SelectedValueNotifier, String?>((ref) {
  final notifier = SelectedValueNotifier();

  // Perform cleanup or log when the provider is disposed
  ref.onDispose(() {
    print("Selected Role Provider disposed");
    // Additional cleanup logic can go here
  });

  return notifier;
});
final selectedsubNotifer =
    StateNotifierProvider<SelectedValueNotifier, String?>((ref) {
  final notifier = SelectedValueNotifier();

  // Perform cleanup or log when the provider is disposed
  ref.onDispose(() {
    print("Selected Role Provider disposed");
    // Additional cleanup logic can go here
  });

  return notifier;
});

final selecteddayNotifer =
    StateNotifierProvider<SelectedValueNotifier, String?>((ref) {
  final notifier = SelectedValueNotifier();

  // Perform cleanup or log when the provider is disposed
  ref.onDispose(() {
    print("Selected Role Provider disposed");
    // Additional cleanup logic can go here
  });

  return notifier;
});
