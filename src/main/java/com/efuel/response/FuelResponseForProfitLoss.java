package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class FuelResponseForProfitLoss {

    private Integer id;

    private String fuelType;

    private Double saleVolume;

    private Double sellerMargin;
}
