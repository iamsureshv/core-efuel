package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class NonFuelStockInput {

    private Integer id;

    private String category;

    private String productType;

    private String productName;

    private Integer quantity;

    private String expirationDate;

    private Double price;

    private Integer petrolPumpId;

}
