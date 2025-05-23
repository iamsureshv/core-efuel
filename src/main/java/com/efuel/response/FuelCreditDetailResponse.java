package com.efuel.response;

import lombok.Data;

@Data
public class FuelCreditDetailResponse {

    private String fuelType;
    private Double fuelQuantity;
    private Double amount;
}
