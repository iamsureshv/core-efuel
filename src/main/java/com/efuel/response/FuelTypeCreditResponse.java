package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class FuelTypeCreditResponse extends CreditResponse {
    private String fuelType;
    private String fillType;
    private Double amount;
    private Double requestedLiters;
}
