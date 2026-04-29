package com.efuel.input;


import lombok.*;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@ToString
public class SalesCalculationInput {
    private Double openingBalance;
    private List<FuelSaleRequest> fuelSaleRequests;
    private List<NonFuelSaleInput> nonFuelSaleInputs;

    private List<SalePaymentInput> salePaymentInputs;
    private List<UpiPaymentInput> upiPaymentInputs;
   private List<ClosingVolumeInput> closingVolumeInputs;
   private Double totalAmount;
}
