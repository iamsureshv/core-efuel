package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class VehicleInput {

    private Integer id;
    private String vehicleType;
    private String vehicleNumber;
    private String fuelType;
    private Double tankCapacity;
    private Integer petrolPumpId;
}

