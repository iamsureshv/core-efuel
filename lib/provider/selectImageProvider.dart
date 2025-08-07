import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class FuelTypeImageNotifier extends StateNotifier<Map<String, File>> {
  FuelTypeImageNotifier() : super({});

  void setImage(String fuelType, File image) {
    state = {
      ...state,
      fuelType: image,
    };
  }

  void removeImage(String fuelType) {
    final newState = {...state};
    newState.remove(fuelType);
    state = newState;
  }

  void clearAll() {
    state = {};
  }
}

final fuelTypeImageProvider =
    StateNotifierProvider<FuelTypeImageNotifier, Map<String, File>>(
        (ref) => FuelTypeImageNotifier());
