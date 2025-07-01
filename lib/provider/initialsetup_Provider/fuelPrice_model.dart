// fuel_price_provider.dart

import 'package:efuelsoft/common/app_imports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Model
class FuelPriceModel {
  final String fuelType;
  final TextEditingController price;

  FuelPriceModel({
    required this.fuelType,
    String? initialPrice,
  }) : price = TextEditingController(text: initialPrice ?? '');

  void dispose() => price.dispose();
}

class FuelPriceNotifier extends StateNotifier<List<FuelPriceModel>> {
  FuelPriceNotifier() : super([]);

  void initialize(List<String> fuelTypes) {
    state = fuelTypes.map((type) => FuelPriceModel(fuelType: type)).toList();
  }

  void updatePriceByFuelType(String fuelType, String price) {
    final updated = state.map((model) {
      if (model.fuelType == fuelType) {
        model.price.text = price;
      }
      return model;
    }).toList();
    state = updated;
  }

  @override
  void dispose() {
    for (final model in state) {
      model.dispose();
    }
    super.dispose();
  }
}


// // Notifier
// class FuelPriceNotifier extends StateNotifier<List<FuelPriceModel>> {
//   FuelPriceNotifier() : super([]);

//   // void initialize(List<String> availableFuelTypes) {
//   //   final models = availableFuelTypes
//   //       .map((fuel) => FuelPriceModel(fuelType: fuel))
//   //       .toList();
//   //   state = models;
//   // }

//   void initialize(List<String> fuelTypes) {
//     state = fuelTypes.map((type) => FuelPriceModel(fuelType: type)).toList();
//   }

//   void updatePrice(int index, String price) {
//     state[index].price.text = price;
//     state = [...state];
//   }

//   @override
//   void dispose() {
//     for (final model in state) {
//       model.dispose();
//     }
//     super.dispose();
//   }
// }

final fuelPriceProvider =
    StateNotifierProvider<FuelPriceNotifier, List<FuelPriceModel>>(
  (ref) => FuelPriceNotifier(),
);


// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// // MODEL
// class FuelPriceModel {
//   String? fuelType;
//   TextEditingController price;

//   FuelPriceModel({
//     this.fuelType,
//     String? initialPrice,
//   }) : price = TextEditingController(text: initialPrice ?? '');

//   // Optional: add a dispose method for cleanup
//   void dispose() {
//     price.dispose();
//   }
// }

// // STATE NOTIFIER
// class FuelPriceNotifier extends StateNotifier<List<FuelPriceModel>> {
//   FuelPriceNotifier() : super([FuelPriceModel()]);

//   void addEntry() {
//     state = [...state, FuelPriceModel()];
//   }

//   void removeEntry(int index) {
//     if (state.length > 1) {
//       // Dispose controller to avoid memory leaks
//       state[index].dispose();
//       final newState = [...state]..removeAt(index);
//       state = newState;
//     }
//   }

//   void updateFuelType(int index, String? fuelType) {
//     final updated = [...state];
//     updated[index].fuelType = fuelType;
//     state = updated;
//   }

//   void updatePrice(int index, String price) {
//     final updated = [...state];
//     updated[index].price.text = price;
//     state = updated;
//   }

//   @override
//   void dispose() {
//     for (final model in state) {
//       model.dispose();
//     }
//     super.dispose();
//   }
// }

// // PROVIDER
// final fuelPriceProvider =
//     StateNotifierProvider<FuelPriceNotifier, List<FuelPriceModel>>(
//   (ref) => FuelPriceNotifier(),
// );
