package com.efuel.input;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CSOReportDetailsInput {
    private Double shortage;
    private String fuelType;
    private Double total;
    private Double receipt;
    private Double sales;
    private Double openingStock;
    private  Double balance;
}
