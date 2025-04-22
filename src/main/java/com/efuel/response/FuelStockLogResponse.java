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
public class FuelStockLogResponse {

    private Integer id;

    private Double currentStock;

    private Double openingStock;

    private Double closingStock;

    private Integer fuelStockId;

    private Integer tankNumber;
}
