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
    private double totalSalesQuantity;
    private double totalPurchaseQuantity;
    private List<MonthWiseNonFuleSalesAndPurchaseResponse> monthlyData;
    private List<DayWiseNonFuleSalesAndPurchaseResponse> dailyTransactions;

}
