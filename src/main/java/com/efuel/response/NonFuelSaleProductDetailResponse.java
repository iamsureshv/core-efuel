package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class NonFuelSaleProductDetailResponse  {
    private String productName;
    private Double uomQty;
    private String paymentType;
    private Double total;

}
