package com.efuel.response;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class DispensingUnitSaleResponse {
    private String fuelType;
    private Double fuelPrice;
    private Integer nozzleId;
    private Integer nozzleNumber;
    private Double openingNozzleReading;
    private Double closingNozzleReading;
    private Double salesVolume;
    private Double salesAmount;
}
