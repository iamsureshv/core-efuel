package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class FuelPurchaseVolumeInput {
    private Integer id;
    private String fuel;
    private String totalPurchaseVolume;
}
