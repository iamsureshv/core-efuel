package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class NonFuelProductResponse {

    private Integer id;
    private String productName;
    private String productCategory;
    private String productType;
    private Integer quantity;
    private String expiryDay;
    private Double price;
}
