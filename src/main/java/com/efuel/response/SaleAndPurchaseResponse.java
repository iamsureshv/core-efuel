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
public class SaleAndPurchaseResponse {
    private String stock_type;
    private Double total_sales_kl;
    private Double total_purchase_kl;
//    private List<MonthWiseSalesAndPurchaseResponse> monthly_data;
//    private List<DayWiseSalesAndPurchaseResponse> daily_transactions;

}
