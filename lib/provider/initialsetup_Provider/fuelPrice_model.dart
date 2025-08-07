import 'package:efuelsoft/common/app_imports.dart';

// Model
// class FuelPriceModel {
//   final String fuelType;
//   final TextEditingController price;

//   FuelPriceModel({
//     required this.fuelType,
//     String? initialPrice,
//   }) : price = TextEditingController(text: initialPrice ?? '');

//   void dispose() => price.dispose();
// }

class FuelPriceModel {
  final String fuelType;
  final TextEditingController price;
  String? errorText;

  FuelPriceModel({
    required this.fuelType,
    String? initialPrice,
    this.errorText,
  }) : price = TextEditingController(text: initialPrice ?? '');

  void dispose() => price.dispose();
}

// class FuelPriceNotifier extends StateNotifier<List<FuelPriceModel>> {
//   FuelPriceNotifier() : super([]);

//   void initialize(List<String> fuelTypes) {
//     state = fuelTypes.map((type) => FuelPriceModel(fuelType: type)).toList();
//   }

//   void updatePriceByFuelType(String fuelType, String price) {
//     final model = state.firstWhereOrNull((m) => m.fuelType == fuelType);
//     model?.price.text = price;
//   }

//   @override
//   void dispose() {
//     for (final model in state) {
//       model.dispose();
//     }
//     super.dispose();
//   }
// }

class FuelPriceNotifier extends StateNotifier<List<FuelPriceModel>> {
  FuelPriceNotifier() : super([]);

  void initialize(List<String> fuelTypes) {
    state = fuelTypes.map((type) => FuelPriceModel(fuelType: type)).toList();
  }

  void updatePriceByFuelType(String fuelType, String price) {
    final updatedList = [...state];
    final index = updatedList.indexWhere((m) => m.fuelType == fuelType);
    if (index != -1) {
      updatedList[index].price.text = price;
      updatedList[index].errorText = null; // clear error on update
      state = updatedList;
    }
  }

  bool validateAll() {
    bool isValid = true;
    final updatedList = [...state];

    for (int i = 0; i < updatedList.length; i++) {
      final model = updatedList[i];
      if (model.price.text.trim().isEmpty) {
        updatedList[i] = FuelPriceModel(
          fuelType: model.fuelType,
          initialPrice: model.price.text,
          errorText: 'Price is required',
        );
        isValid = false;
      } else {
        updatedList[i] = FuelPriceModel(
          fuelType: model.fuelType,
          initialPrice: model.price.text,
          errorText: null,
        );
      }
    }

    state = updatedList;
    return isValid;
  }

  void clear() {
    for (final model in state) {
      model.price.clear();
    }
  }

  @override
  void dispose() {
    for (final model in state) {
      model.dispose();
    }
    super.dispose();
  }
}

final fuelPriceProvider =
    StateNotifierProvider<FuelPriceNotifier, List<FuelPriceModel>>(
  (ref) => FuelPriceNotifier(),
);
