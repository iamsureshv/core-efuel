package com.efuel.input;

import com.efuel.model.NozzleReading;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.apache.catalina.LifecycleState;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class SaleCalculationInput {

    private String dispensingUnitSerialNo;

    private List<NozzleReadingInput> nozzleReadingInputs;

}
