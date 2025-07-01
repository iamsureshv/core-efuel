import 'package:efuelsoft/model/create_sales_calculation_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SalesCalculationNotifier
    extends StateNotifier<CreateSalesCalculationModel> {
  SalesCalculationNotifier() : super(CreateSalesCalculationModel());

  void setOpeningBalance(double balance) {
    state = state.copyWith(openingBalance: balance);
  }

  void setTotalAmount(double balance) {
    state = state.copyWith(totalAmount: balance);
  }

  void updateFuelSaleRequests(List<FuelSaleRequests> updatedList) {
    state = state.copyWith(fuelSaleRequests: updatedList);
  }

  void addSalePayment(SalePaymentInputs payment) {
    final updatedList = [...?state.salePaymentInputs, payment];
    state = state.copyWith(salePaymentInputs: updatedList);
  }

  void setSalePayments(List<SalePaymentInputs> payments) {
    state = state.copyWith(salePaymentInputs: payments);
  }

  void setUpiPayments(List<UpiPaymentInputs> payments) {
    state = state.copyWith(upiPaymentInputs: payments);
  }

  void addClosingVolume(List<ClosingVolumeInputs> inputs) {
    final updated = [...?state.closingVolumeInputs, ...inputs];
    state = state.copyWith(closingVolumeInputs: updated);
  }

  void setClosingVolumes(List<ClosingVolumeInputs> inputs) {
    state = state.copyWith(closingVolumeInputs: inputs);
  }

  void reset() {
    state = CreateSalesCalculationModel();
  }
}

// Add this inside CreateSalesCalculationModel
extension CopyWithExtension on CreateSalesCalculationModel {
  CreateSalesCalculationModel copyWith({
    double? openingBalance,
    List<FuelSaleRequests>? fuelSaleRequests,
    List<SalePaymentInputs>? salePaymentInputs,
    List<UpiPaymentInputs>? upiPaymentInputs,
    List<ClosingVolumeInputs>? closingVolumeInputs,
    double? totalAmount,
  }) {
    return CreateSalesCalculationModel(
        openingBalance: openingBalance ?? this.openingBalance,
        fuelSaleRequests: fuelSaleRequests ?? this.fuelSaleRequests,
        salePaymentInputs: salePaymentInputs ?? this.salePaymentInputs,
        upiPaymentInputs: upiPaymentInputs ?? this.upiPaymentInputs,
        closingVolumeInputs: closingVolumeInputs ?? this.closingVolumeInputs,
        totalAmount: totalAmount ?? this.totalAmount);
  }
}
