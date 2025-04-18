package com.efuel.input;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class SalesInput {
    private Integer testingQuantity;
    private Double yesterdaySales;
    private Double todaysSales;
    private Double cumulativeSales;
    private String  fuelType;
}
