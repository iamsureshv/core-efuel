package com.efuel.input;

import jakarta.persistence.Column;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CompetitorInput {

    private Integer id;
    private String competitorName;
    private String month;
    private String fuel;
    private String totalPurchaseVolume;
    private Integer petrolPumpId;
}
