// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';

// class SalesCalculationNotifier extends StateNotifier<SalesCalculationState> {
//   SalesCalculationNotifier() : super(SalesCalculationState());

//   void setData({
//     required List<String> unitTabs,
//     required List<DispensingUnitSalesDetailResponses> unitResponses,
//     required List<ClosingVolumeResponses> closingResponses,
//   }) {
//     state = SalesCalculationState(
//       unitTabs: unitTabs,
//       unitResponses: unitResponses,
//       closingResponses: closingResponses,
//     );
//   }

//     void setClosingResponses(List<ClosingVolumeResponses> responses) {
//     state = state.copyWith(closingResponses: responses);
//   }

//   void clearData() {
//     state = SalesCalculationState();
//   }
// }


// final salesCalculationCacheProvider = StateNotifierProvider<SalesCalculationNotifier, SalesCalculationState>(
//   (ref) => SalesCalculationNotifier(),
// );


import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';

class SalesCalculationNotifier extends StateNotifier<SalesCalculationState> {
  SalesCalculationNotifier() : super(SalesCalculationState());

  /// 🔹 Track if the cache has already been initialized
  bool _cacheInitialized = false;

  /// Set initial data (only once!)
  void setData({
    required List<String> unitTabs,
    required List<DispensingUnitSalesDetailResponses> unitResponses,
    required List<ClosingVolumeResponses> closingResponses,
  }) {
    // ✅ Assert in debug mode to prevent accidental overwrite
    assert(!_cacheInitialized,
        "SalesCalculationCache already initialized! Avoid calling setData inside builders/TabBarView.");

    state = SalesCalculationState(
      unitTabs: unitTabs,
      unitResponses: unitResponses,
      closingResponses: closingResponses,
    );

    _cacheInitialized = true;
  }

  /// Update only closing responses
  void setClosingResponses(List<ClosingVolumeResponses> responses) {
    state = state.copyWith(closingResponses: responses);
  }

  /// Clear all cache
  void clearData() {
    state = SalesCalculationState();
    _cacheInitialized = false;
  }

  
}

/// Provider for UI
final salesCalculationCacheProvider =
    StateNotifierProvider<SalesCalculationNotifier, SalesCalculationState>(
  (ref) => SalesCalculationNotifier(),
);
