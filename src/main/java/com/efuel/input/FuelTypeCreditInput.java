package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class FuelTypeCreditInput extends CreditInput {
    private String fuelType;
    private String fillType;
    private Double amount;
    private Double requestedLiters;
}
