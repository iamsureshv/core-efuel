package com.efuel.input;

import com.efuel.model.Nozzle;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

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

    private String despensingUnitSno;

    private List<NozzleInput> nozzle1;

}
