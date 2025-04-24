import 'package:efuelsoft/model/create_dsr_api_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fuelDipProvider =
    StateNotifierProvider<FuelDipNotifier, List<SalesEntry>>((ref) {
  return FuelDipNotifier();
});

class FuelDipNotifier extends StateNotifier<List<SalesEntry>> {
  FuelDipNotifier() : super([]);

  // void updateFuelDip(String fuelType, List<DipDetails> dipDetails) {
  //   final existingIndex =
  //       state.indexWhere((element) => element.fuelType == fuelType);

  //   if (existingIndex != -1) {
  //     // Update existing fuel type
  //     state = [
  //       for (int i = 0; i < state.length; i++)
  //         if (i == existingIndex)
  //           SalesEntry(fuelType: fuelType, dipDetails: dipDetails)
  //         else
  //           state[i]
  //     ];
  //   } else {
  //     // Add new fuel type
  //     state = [
  //       ...state,
  //       SalesEntry(fuelType: fuelType, dipDetails: dipDetails)
  //     ];
  //   }
  // }

  // void updateStockDetails(String fuelType, List<StockDetails> stockDetails) {
  //   final existingIndex =
  //       state.indexWhere((element) => element.fuelType == fuelType);

  //   if (existingIndex != -1) {
  //     // Update existing fuel type with stock details
  //     final existing = state[existingIndex];
  //     state = [
  //       for (int i = 0; i < state.length; i++)
  //         if (i == existingIndex)
  //           SalesEntry(
  //             fuelType: fuelType,
  //             dipDetails: existing.dipDetails,
  //             stockDetails: stockDetails,
  //           )
  //         else
  //           state[i]
  //     ];
  //   } else {
  //     state = [
  //       ...state,
  //       SalesEntry(fuelType: fuelType, stockDetails: stockDetails),
  //     ];
  //   }
  // }

  // void updateFuelDip(String fuelType, List<DipDetails> dipDetails) {
  //   final existingIndex = state.indexWhere((e) => e.fuelType == fuelType);

  //   if (existingIndex != -1) {
  //     final existing = state[existingIndex];
  //     state = [
  //       for (int i = 0; i < state.length; i++)
  //         if (i == existingIndex)
  //           existing.copyWith(dipDetails: dipDetails)
  //         else
  //           state[i]
  //     ];
  //   } else {
  //     state = [
  //       ...state,
  //       SalesEntry(fuelType: fuelType, dipDetails: dipDetails)
  //     ];
  //   }
  // }

  // void updateStockDetails(String fuelType, List<StockDetails> stockDetails) {
  //   final existingIndex = state.indexWhere((e) => e.fuelType == fuelType);

  //   if (existingIndex != -1) {
  //     final existing = state[existingIndex];
  //     state = [
  //       for (int i = 0; i < state.length; i++)
  //         if (i == existingIndex)
  //           existing.copyWith(stockDetails: stockDetails)
  //         else
  //           state[i]
  //     ];
  //   } else {
  //     state = [
  //       ...state,
  //       SalesEntry(fuelType: fuelType, stockDetails: stockDetails)
  //     ];
  //   }
  // }

//   void updateFuelDip(String selectedTabName, List<DipDetails> dipDetails) {
//     final fuelType = selectedTabName; // use tab as identifier
//     final existingIndex = state.indexWhere((e) => e.fuelType == fuelType);

//     if (existingIndex != -1) {
//       final existing = state[existingIndex];
//       state = [
//         for (int i = 0; i < state.length; i++)
//           if (i == existingIndex)
//             existing.copyWith(dipDetails: dipDetails)
//           else
//             state[i]
//       ];
//     } else {
//       state = [
//         ...state,
//         SalesEntry(fuelType: fuelType, dipDetails: dipDetails)
//       ];
//     }
//   }

//   void updateStockDetails(
//       String selectedTabName, List<StockDetails> stockDetails) {
//     final fuelType = selectedTabName; // use tab as identifier
//     final existingIndex = state.indexWhere((e) => e.fuelType == fuelType);

//     if (existingIndex != -1) {
//       final existing = state[existingIndex];
//       state = [
//         for (int i = 0; i < state.length; i++)
//           if (i == existingIndex)
//             existing.copyWith(stockDetails: stockDetails)
//           else
//             state[i]
//       ];
//     } else {
//       state = [
//         ...state,
//         SalesEntry(fuelType: fuelType, stockDetails: stockDetails)
//       ];
//     }
//   }
// }

  void updateFuelDip(String selectedTabName, List<DipDetails> dipDetails) {
    final fuelType = selectedTabName;
    final existingIndex = state.indexWhere((e) => e.fuelType == fuelType);

    if (existingIndex != -1) {
      final existing = state[existingIndex];
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == existingIndex)
            existing.copyWith(
                dipDetails: dipDetails, stockDetails: existing.stockDetails)
          else
            state[i]
      ];
    } else {
      state = [
        ...state,
        SalesEntry(fuelType: fuelType, dipDetails: dipDetails, stockDetails: [])
      ];
    }
  }

  void updateStockDetails(
      String selectedTabName, List<StockDetails> stockDetails) {
    final fuelType = selectedTabName;
    final existingIndex = state.indexWhere((e) => e.fuelType == fuelType);

    if (existingIndex != -1) {
      final existing = state[existingIndex];
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == existingIndex)
            existing.copyWith(
                dipDetails: existing.dipDetails, stockDetails: stockDetails)
          else
            state[i]
      ];
    } else {
      state = [
        ...state,
        SalesEntry(
            fuelType: fuelType, dipDetails: [], stockDetails: stockDetails)
      ];
    }
  }

  // void updateSalesEntry({
  //   required String fuelType,
  //   List<DipDetails>? newDipDetails,
  //   List<StockDetails>? newStockDetails,
  // }) {
  //   final index = state.indexWhere((e) => e.fuelType == fuelType);

  //   if (index != -1) {
  //     final existing = state[index];
  //     state = [
  //       for (int i = 0; i < state.length; i++)
  //         if (i == index)
  //           existing.copyWith(
  //             dipDetails: newDipDetails ?? existing.dipDetails,
  //             stockDetails: newStockDetails ?? existing.stockDetails,
  //           )
  //         else
  //           state[i]
  //     ];
  //   } else {
  //     state = [
  //       ...state,
  //       SalesEntry(
  //         fuelType: fuelType,
  //         dipDetails: newDipDetails ?? [],
  //         stockDetails: newStockDetails ?? [],
  //       )
  //     ];
  //   }
  // }

  void updateSalesEntry({
    required String fuelType,
    DipDetails? newDip,
    StockDetails? newStock,
  }) {
    final index = state.indexWhere((entry) => entry.fuelType == fuelType);

    if (index != -1) {
      final existing = state[index];

      // Update dipDetails
      final updatedDipDetails = [...existing.dipDetails];
      if (newDip != null) {
        final dipIndex = updatedDipDetails
            .indexWhere((d) => d.tankNumber == newDip.tankNumber);
        if (dipIndex != -1) {
          updatedDipDetails[dipIndex] = newDip;
        } else {
          updatedDipDetails.add(newDip);
        }
      }

      // Update stockDetails
      final updatedStockDetails = [...existing.stockDetails];
      if (newStock != null) {
        final stockIndex = updatedStockDetails
            .indexWhere((s) => s.tankNumber == newStock.tankNumber);
        if (stockIndex != -1) {
          updatedStockDetails[stockIndex] = newStock;
        } else {
          updatedStockDetails.add(newStock);
        }
      }

      // Replace the old item
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == index)
            SalesEntry(
              fuelType: fuelType,
              dipDetails: updatedDipDetails,
              stockDetails: updatedStockDetails,
            )
          else
            state[i]
      ];
    } else {
      // Add new entry
      state = [
        ...state,
        SalesEntry(
          fuelType: fuelType,
          dipDetails: newDip != null ? [newDip] : [],
          stockDetails: newStock != null ? [newStock] : [],
        )
      ];
    }
  }

//   void replaceSalesEntry({
//     required String fuelType,
//     List<DipDetails>? newDipList,
//     List<StockDetails>? newStockList,
//   }) {
//     // Step 1: Deduplicate state by keeping the last entry per fuelType
//     final uniqueMap = <String, SalesEntry>{};
//     for (var entry in state) {
//       uniqueMap[entry.fuelType] = entry;
//     }

//     // Step 2: Apply the update or addition
//     final cleanedState = uniqueMap.values.toList();
//     final index =
//         cleanedState.indexWhere((entry) => entry.fuelType == fuelType);

//     if (index != -1) {
//       final existing = cleanedState[index];
//       cleanedState[index] = SalesEntry(
//         fuelType: fuelType,
//         dipDetails: newDipList ?? existing.dipDetails,
//         stockDetails: newStockList ?? existing.stockDetails,
//       );
//     } else {
//       cleanedState.add(
//         SalesEntry(
//           fuelType: fuelType,
//           dipDetails: newDipList ?? [],
//           stockDetails: newStockList ?? [],
//         ),
//       );
//     }

//     // ✅ Step 3: Now update the state (always!)
//     state = cleanedState;
//   }
// }

  void replaceSalesEntry({
    required String fuelType,
    List<DipDetails>? newDipList,
    List<StockDetails>? newStockList,
    List<SalesDetails>? newSalesList,
  }) {
    // Step 1: Deduplicate state based on both fuelType and tankNumber
    final uniqueMap = <String, SalesEntry>{};
    for (var entry in state) {
      // Create a unique key based on fuelType and tankNumber (or other properties)
      final uniqueKey = entry.fuelType +
          '-' +
          entry.dipDetails.map((d) => d.tankNumber.toString()).join(',');

      // Keep the last occurrence for each unique key
      uniqueMap[uniqueKey] = entry;
    }

    // Step 2: Apply the update or addition
    final cleanedState = uniqueMap.values.toList();
    final index =
        cleanedState.indexWhere((entry) => entry.fuelType == fuelType);

    if (index != -1) {
      final existing = cleanedState[index];
      cleanedState[index] = SalesEntry(
        fuelType: fuelType,
        dipDetails: newDipList ?? existing.dipDetails,
        stockDetails: newStockList ?? existing.stockDetails,
        salesDetails: newSalesList ?? existing.salesDetails,
      );
    } else {
      cleanedState.add(
        SalesEntry(
          fuelType: fuelType,
          dipDetails: newDipList ?? [],
          stockDetails: newStockList ?? [],
          salesDetails: newSalesList ?? [],
        ),
      );
    }

    // Step 3: Now update the state (always!)
    state = cleanedState;
  }
}
