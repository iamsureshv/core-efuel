package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class NozzleReadingInput {

    private String nozzleNo;

    private Double openingNozzleReading;

    private Double closingNozzleReading;

    private Double salesVolume;

    private Double saleAmount;
}
