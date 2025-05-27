package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ProfitLossExcelResponse {

    private String monthYear;
    private Double profitAndLoss;
    private Double totalExpense;
    private Double totalFuelRevenue;
    private Double totalNonFuelRevenue;

}
