package com.efuel.input;

import jakarta.persistence.criteria.CriteriaBuilder;
import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class NonFuelPurchaseInput extends FuelPurchaseInput {

    private Double grossAmount;
    private Double schemaDiscount;
    private Double taxableAmount;
    private Double cgst;
    private Double sgst;
    private Double netTotal;
    private Double invoiceAmount;
    private List<ProductInput> productInputs;

}
