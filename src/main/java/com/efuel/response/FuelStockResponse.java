package com.efuel.response;

import jakarta.persistence.Column;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class FuelStockResponse {

    private Integer id;

    private String fuelType;

    private Double tankCapacity;

    private Double currentStock;

    private Double openingStock;

    private Double closingStock;

    private Integer petrolPumpId;

    private Integer tank;

    private  String uom;
}
