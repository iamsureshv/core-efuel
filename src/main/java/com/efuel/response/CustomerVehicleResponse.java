package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CustomerVehicleResponse {

    private Integer vehicleId;
    private String vehicleType;
    private String vehicleNumber;
    private String fuelType;
    private Double tankCapacity;

}
