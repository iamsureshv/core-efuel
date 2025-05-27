package com.efuel.response;

import jakarta.persistence.Column;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ProfitAndLossResponse {

    private Integer id;
    private Double dealerMargin;
    private Double profitAndLoss;
    private Double miscellaneous;
    private Double totalFuelRevenue;
    private Double totalNonFuelRevenue;
    private Double totalExpense;
    private List<FuelResponseForProfitLoss> fuelResponseForProfitLosses;
    private List<NonFuelResponseForProfitLoss> nonFuelResponseForProfitLosses;
    private List<ExpenseResponseForProfitLoss> expenseResponseForProfitLosses;

}
