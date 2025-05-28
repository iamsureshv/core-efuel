package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class DayWiseNonFuleSalesAndPurchaseResponse {
    private String date;
    private String productType;
    private String type;
    private double quantityKl;
}
