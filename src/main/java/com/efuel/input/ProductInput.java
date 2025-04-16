package com.efuel.input;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ProductInput {
    private Integer id;
    private String productCategory;
    private String productName;
    private String productType;
    private Double uomQuantity;
    private Double price;
    private Integer creditId;
    private Integer purchaseId;
}
