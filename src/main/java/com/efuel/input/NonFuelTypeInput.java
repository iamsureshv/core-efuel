package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
public class NonFuelTypeInput extends CreditInput {
    private String productCategory;
    private String productName;
    private String productType;
    private Integer uomQuantity;
}
