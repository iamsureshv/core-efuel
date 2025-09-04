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
public class SalesData {
    private Integer tankNumber;
    private Integer testingQuantity;
    private Double todaysSales;
    private Double cumulativeSales;
    private Double yesterdaysSales;

}
