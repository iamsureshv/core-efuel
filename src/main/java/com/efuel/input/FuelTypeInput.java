package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class FuelTypeInput {
    private Integer id;
    private String fuelType;
    private Double litres;
    private Double baseValue;
    private Double vat;
    private Double tcs;
    private Double amount;
}
