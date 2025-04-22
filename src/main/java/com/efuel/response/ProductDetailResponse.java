package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class ProductDetailResponse {
    private String productName;
    private String productCategory;
    private String productType;
    private Double price;
    private Double givenQuantity;
    private Double approvedQuantity;
    private Double requestedQuantity;
}
