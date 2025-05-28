package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Setter
@Getter
@AllArgsConstructor
@NoArgsConstructor
public class FuelPriceInput {
    private String fuelType;
    private String price;
    private Integer petrolPumpId;
    private String remark;
    private Integer userId;
}
