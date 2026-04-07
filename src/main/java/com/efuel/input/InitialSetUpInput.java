package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;
import java.util.Map;


@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class InitialSetUpInput {

    private PetrolPumpRequest request;
    private String fuelTypes;
    private String nonFuelProducts;
    private List<FuelStockInput> fuelStorage;
    private List<NonFuelStockInput> nonFuelStock;
    private List<OperationHourInput> operationHours;
    private List<FuelPriceInput> fuelPrice;
    private List<SellerMarginInput> sellerMarginInputs;

    private String adminApprovals;
    private String paymentMethod;

    private Double yesterdayClosingBalance;


}
