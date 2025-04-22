package com.efuel.response;

import com.efuel.model.Nozzle;
import com.efuel.model.NozzleReading;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class MeterData {
    private String dispensingUnitSNo;
//    private Double nozzle1;
//    private Double nozzle2;
    private List<NozzleReading> nozzles;
}
