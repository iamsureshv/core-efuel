package com.efuel.input;

import lombok.*;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@ToString
public class NozzleInput {

    private String nozzleNo;

    private Double closingReading;

    private Integer nozzleId;

    private Integer nozzleNumber;

    private String fuelType;

    private Integer tankNumber;
}
