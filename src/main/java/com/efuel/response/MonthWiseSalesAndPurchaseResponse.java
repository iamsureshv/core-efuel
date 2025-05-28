package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class MonthWiseSalesAndPurchaseResponse {
    private String month;
    private String fuelType;
    private double salesKl;
    private double purchaseKl;
}
