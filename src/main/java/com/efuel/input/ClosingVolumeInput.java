package com.efuel.input;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class ClosingVolumeInput {
    private String fuelType;
    private List<Double> closingVolume;
    private List<Integer> fuelStockIds;
    private Integer petrolPumpId;
    private List<Integer> tankNumbers;
}
