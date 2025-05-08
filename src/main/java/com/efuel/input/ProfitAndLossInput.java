package com.efuel.input;

import jakarta.persistence.Column;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ProfitAndLossInput {

    private String fuelType;
    private Double salesVolume;
    private Double stockVolume;
    private Double salesMargin;
    private Double dealerMargin;
    private Double expense;
    private Double profitAndLoss;
    private Integer petrolPumpId;
    private String monthYear;

}
