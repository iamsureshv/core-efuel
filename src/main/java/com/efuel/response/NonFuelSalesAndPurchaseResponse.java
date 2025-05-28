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
public class NonFuelSalesAndPurchaseResponse {
    private double totalSalesKl;
    private double totalPurchaseKl;
    private List<MonthWiseNonFuleSalesAndPurchaseResponse> monthlyData;
    private List<DayWiseNonFuleSalesAndPurchaseResponse> dailyTransactions;

}
