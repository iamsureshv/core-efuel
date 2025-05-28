package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class DayWiseSalesAndPurchaseResponse {
    private String date;
    private String fuelType;
    private String type;
    private double quantityKl;
}
