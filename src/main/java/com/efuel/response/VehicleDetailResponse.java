package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class VehicleDetailResponse {
    private String vehicleNumber;
    private String fuelType;
    private String fillType;
    private Double requestedLitres;
    private Double approvedLitres;
    private Double givenLitres;
    private Double amount;
    private String driverPhoto;
    private String receiptPhoto;
}
