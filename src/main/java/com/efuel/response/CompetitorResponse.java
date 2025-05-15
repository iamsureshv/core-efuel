package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CompetitorResponse {

    private String fuelType;
    private Double totalPurchaseVolumeOfCompetitorOne;
    private Double totalPurchaseVolumeOfCompetitorTwo;
    private String month;
}
