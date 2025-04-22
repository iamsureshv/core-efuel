package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class FuelStockInput {

    private Integer id;

    private String fuelType;

    private Double tankCapacity;

    private Double currentStock;

    private Double closingStock;

    private Double openStock;

    private Integer petrolPumpId;

    private Integer tankNumber;

    private Double receipt;

    private Double openingStock;
}
