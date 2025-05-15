package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class NonFuelSaleResponse {

    private Integer id;

    private String productCategory;

    private String brand;

    private String productType;

    private Double uomQty; // Unit of Measurement or Quantity

    private String paymentType;

    private Double total;

    public NonFuelSaleResponse(String category, List<ProductTypeGroup> productTypeGroups) {
    }
}
