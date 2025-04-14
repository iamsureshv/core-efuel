package com.efuel.input;

import lombok.*;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
@ToString
public class DispensingUnitInput {

    private Integer petrolPumpId;

    private String dispensingUnitSerialNo;

    private List<NozzleInput> nozzleInputs;
}
