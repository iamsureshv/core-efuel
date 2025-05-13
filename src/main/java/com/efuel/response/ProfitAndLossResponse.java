package com.efuel.response;

import jakarta.persistence.Column;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ProfitAndLossResponse {

    private Integer id;
    private String fuelType;
    private Double salesVolume;
    private Double stockVolume;
    private Double salesMargin;
    private Double dealerMargin;
    private Double expense;
    private Double profitAndLoss;
    private String submitDate;
}
