package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class DailySaleRegisterInput {

    private Integer petrolPumpId;
    private String fuelType;
    private List<DipInput> dipInputs;
    private List<FuelStockInput> fuelStockInputs;

}
