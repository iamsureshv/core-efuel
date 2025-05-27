package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class FuelRevenueInput {

    private String fuelType;

    private Double salesVolume;

    private Double salesMargin;

}
