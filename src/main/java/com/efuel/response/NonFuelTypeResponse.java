package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class NonFuelTypeResponse extends CreditResponse {
    private String productCategory;
    private String productName;
    private String productType;
    private Integer uomQuantity;
}
