import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';

class SalesCalculationNotifier extends StateNotifier<SalesCalculationState> {
  SalesCalculationNotifier() : super(SalesCalculationState());

  void setData({
    required List<String> unitTabs,
    required List<DispensingUnitSalesDetailResponses> unitResponses,
    required List<ClosingVolumeResponses> closingResponses,
  }) {
    state = SalesCalculationState(
      unitTabs: unitTabs,
      unitResponses: unitResponses,
      closingResponses: closingResponses,
    );
  }

  void clearData() {
    state = SalesCalculationState();
  }
}


final salesCalculationCacheProvider = StateNotifierProvider<SalesCalculationNotifier, SalesCalculationState>(
  (ref) => SalesCalculationNotifier(),
);