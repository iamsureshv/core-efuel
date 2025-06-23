import 'package:efuelsoft/common/app_imports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// MODEL
class FuelPriceModel {
  String? fuelType;
  TextEditingController price;

  FuelPriceModel({
    this.fuelType,
    String? initialPrice,
  }) : price = TextEditingController(text: initialPrice ?? '');

  // Optional: add a dispose method for cleanup
  void dispose() {
    price.dispose();
  }
}

// STATE NOTIFIER
class FuelPriceNotifier extends StateNotifier<List<FuelPriceModel>> {
  FuelPriceNotifier() : super([FuelPriceModel()]);

  void addEntry() {
    state = [...state, FuelPriceModel()];
  }

  void removeEntry(int index) {
    if (state.length > 1) {
      // Dispose controller to avoid memory leaks
      state[index].dispose();
      final newState = [...state]..removeAt(index);
      state = newState;
    }
  }

  void updateFuelType(int index, String? fuelType) {
    final updated = [...state];
    updated[index].fuelType = fuelType;
    state = updated;
  }

  void updatePrice(int index, String price) {
    final updated = [...state];
    updated[index].price.text = price;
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

// PROVIDER
final fuelPriceProvider =
    StateNotifierProvider<FuelPriceNotifier, List<FuelPriceModel>>(
  (ref) => FuelPriceNotifier(),
);



// // fuel_price_provider.dart
// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// // Model
// // class FuelPriceModel {
// //   final String? fuelType;
// //   final String price;

// //   FuelPriceModel({this.fuelType, required this.price});

// //   FuelPriceModel copyWith({String? fuelType, String? price}) {
// //     return FuelPriceModel(
// //       fuelType: fuelType ?? this.fuelType,
// //       price: price ?? this.price,
// //     );
// //   }
// // }

// class FuelPriceModel {
//   String? fuelType;
//   TextEditingController price;

//   FuelPriceModel({
//     this.fuelType,
//     String? initialPrice,
//   }) : price = TextEditingController(text: initialPrice ?? '');
// }

// // StateNotifier
// class FuelPriceNotifier extends StateNotifier<List<FuelPriceModel>> {
//   FuelPriceNotifier() : super([FuelPriceModel(price: '')]);

//   void addEntry() {
//     state = [...state, FuelPriceModel(price: '')];
//   }

//   void removeEntry(int index) {
//     if (state.length > 1) {
//       final newState = [...state]..removeAt(index);
//       state = newState;
//     }
//   }

//   void updateFuelType(int index, String? fuelType) {
//     final updated = [...state];
//     updated[index] = updated[index].copyWith(fuelType: fuelType);
//     state = updated;
//   }

//   void updatePrice(int index, String price) {
//     final updated = [...state];
//     updated[index] = updated[index].copyWith(price: price);
//     state = updated;
//   }
// }

// // Provider
// final fuelPriceProvider =
//     StateNotifierProvider<FuelPriceNotifier, List<FuelPriceModel>>(
//   (ref) => FuelPriceNotifier(),
// );
