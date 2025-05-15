package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.checkerframework.common.aliasing.qual.NonLeaked;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ClosingVolumeResponse {
    private String  fuelType;
    private Double closingVolume;
}
