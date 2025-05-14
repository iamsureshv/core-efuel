// fuel_price_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Model
class FuelPriceModel {
  final String? fuelType;
  final String price;

  FuelPriceModel({this.fuelType, required this.price});

  FuelPriceModel copyWith({String? fuelType, String? price}) {
    return FuelPriceModel(
      fuelType: fuelType ?? this.fuelType,
      price: price ?? this.price,
    );
  }
}


// StateNotifier
class FuelPriceNotifier extends StateNotifier<List<FuelPriceModel>> {
  FuelPriceNotifier() : super([FuelPriceModel(price: '')]);

  void addEntry() {
    state = [...state, FuelPriceModel(price: '')];
  }

  void removeEntry(int index) {
    if (state.length > 1) {
      final newState = [...state]..removeAt(index);
      state = newState;
    }
  }

  void updateFuelType(int index, String? fuelType) {
    final updated = [...state];
    updated[index] = updated[index].copyWith(fuelType: fuelType);
    state = updated;
  }

  void updatePrice(int index, String price) {
    final updated = [...state];
    updated[index] = updated[index].copyWith(price: price);
    state = updated;
  }
}

// Provider
final fuelPriceProvider = StateNotifierProvider<FuelPriceNotifier, List<FuelPriceModel>>(
  (ref) => FuelPriceNotifier(),
);