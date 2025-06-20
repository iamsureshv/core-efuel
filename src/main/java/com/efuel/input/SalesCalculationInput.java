package com.efuel.input;


import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class SalesCalculationInput {
    private Double openingBalance;
    private List<FuelSaleRequest> fuelSaleRequests;
    private List<NonFuelSaleInput> nonFuelSaleInputs;

    private List<SalePaymentInput> salePaymentInputs;
    private List<UpiPaymentInput> upiPaymentInputs;
   private List<ClosingVolumeInput> closingVolumeInputs;
   private Double totalAmount;
}
