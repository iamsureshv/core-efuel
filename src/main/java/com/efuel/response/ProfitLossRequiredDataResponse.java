package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ProfitLossRequiredDataResponse {

    private List<FuelResponseForProfitLoss> fuelResponseForProfitLoss;

    private List<NonFuelResponseForProfitLoss> nonFuelResponseForProfitLoss;

    private List<ExpenseResponseForProfitLoss> expenseResponseForProfitLoss;

}
