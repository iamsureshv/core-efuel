package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class MonthWiseNonFuleSalesAndPurchaseResponse {
    private String month;
    private String productType;
    private String productCategory;
    private double salesQuantity;
    private double purchaseQuantity;
}
