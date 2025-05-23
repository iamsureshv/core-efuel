package com.efuel.response;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class SaleDetailsResponse {
    private Integer nozzleId;
    private Double closingNozzleReading;
    private Double openingNozzleReading;
    private Double salesVolume;
    private Double salesAmount;
    private Double cumulativeVolume;

}
