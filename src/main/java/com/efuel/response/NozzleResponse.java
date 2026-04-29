package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class NozzleResponse {

    private Integer nozzleId;

    private Integer nozzleNumber;

    private String fuelType;

    private Integer tankNumber;

    private Integer closingReading;

    private Integer nozzleReadingId;

}
