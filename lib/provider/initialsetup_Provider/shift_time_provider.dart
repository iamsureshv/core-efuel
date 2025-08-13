// lib/providers/shift_time_provider.dart
// import 'package:efuelsoft/Screens/setup/operation_time_screen.dart';
import 'package:efuelsoft/model/shift_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


class ShiftTimeNotifier extends StateNotifier<List<ShiftTime>> {
  ShiftTimeNotifier() : super(List.generate(3, (_) => ShiftTime()));

  void updateTime(int index, TimeOfDay time, bool isStartTime) {
    final updatedShift = [...state];
    if (isStartTime) {
      updatedShift[index].startTime = time;
    } else {
      updatedShift[index].endTime = time;
    }
    state = updatedShift;
  }
}

final shiftTimeProvider =
    StateNotifierProvider<ShiftTimeNotifier, List<ShiftTime>>(
  (ref) => ShiftTimeNotifier(),
);
