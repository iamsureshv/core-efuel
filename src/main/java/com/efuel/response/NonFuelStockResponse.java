package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class NonFuelStockResponse {

    private Integer id;

    private String productCategory;

    private String productType;

    private String productName;

    private Integer quantity;

    private String expiryDay;

    private Double price;

}
