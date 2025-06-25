package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.checkerframework.common.aliasing.qual.NonLeaked;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ClosingVolumeResponse {
    private String  fuelType;
    private List<Integer> fuelStockIds;
    private List<Double> closingVolume;
    private List<Integer> tankNumbers;
}
