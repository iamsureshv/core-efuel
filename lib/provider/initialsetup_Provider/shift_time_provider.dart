import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/shift_time.dart';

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
