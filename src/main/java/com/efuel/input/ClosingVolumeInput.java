package com.efuel.input;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class ClosingVolumeInput {
    private String fuelType;
    private Double closingVolume;
    private Integer fuelStockId;
    private Integer petrolPumpId;
    private List<Integer> tankNumbers;
}
