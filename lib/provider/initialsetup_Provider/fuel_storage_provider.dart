import 'package:flutter_riverpod/flutter_riverpod.dart';
class FuelTank {
  String? fuelType;
  String tankNo;
  String tankCapacity;
  String availableFuel;

  FuelTank({
    this.fuelType,
    required this.tankNo,
    required this.tankCapacity,
    required this.availableFuel,
  });
}


class FuelTankNotifier extends StateNotifier<List<FuelTank>> {
  FuelTankNotifier() : super([FuelTank(tankNo: '', tankCapacity: '', availableFuel: '')]);

  void addTank() {
    state = [
      ...state,
      FuelTank(tankNo: '', tankCapacity: '', availableFuel: ''),
    ];
  }

  void removeTank(int index) {
    final newState = [...state];
    newState.removeAt(index);
    state = newState;
  }

  void updateTank(int index, FuelTank tank) {
    final newState = [...state];
    newState[index] = tank;
    state = newState;
  }
}

final fuelTankProvider = StateNotifierProvider<FuelTankNotifier, List<FuelTank>>(
  (ref) => FuelTankNotifier(),
);
