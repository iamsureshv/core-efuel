package com.efuel.input;

import com.efuel.model.FuelRevenue;
import com.efuel.model.NonFuelRevenue;
import lombok.*;

import java.util.List;

@AllArgsConstructor
@NoArgsConstructor
@Builder
@Getter
@Setter
public class ProfitLossInput {

    private Integer id;
    private Integer petrolPumpId;
    private String monthYear;
    private Double dealerMargin;
    private Double miscellaneous;
    private Double totalProfitAndLoss;
    private Double totalFuelRevenue;
    private Double nonFuelRevenue;
    private Double totalExpense;
    private List<FuelRevenueInput> fuelRevenueInputs;
    private List<NonFuelRevenueInput> nonFuelRevenueInputs;
    private List<ProfitLossExpenseInput> profitLossExpenseInputs;
}
