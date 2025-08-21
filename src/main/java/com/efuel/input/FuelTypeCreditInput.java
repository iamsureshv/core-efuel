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
@JsonInclude(JsonInclude.Include.NON_NULL)
public class FuelTypeCreditInput extends CreditInput {
    private String fuelType;
    private String fillType;
    private Double price;
    private Boolean fullTank;
    private Double requestedLiters;
    private String recipientName;

}

