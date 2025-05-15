package com.efuel.input;

import jakarta.persistence.Column;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;
import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CompetitorInput {

    private Integer id;
    private String competitorName;
    private String month;
    private Integer petrolPumpId;
    List<FuelPurchaseVolumeInput> fuelPurchaseVolumeInputs;


}
