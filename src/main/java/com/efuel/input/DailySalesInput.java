package com.efuel.input;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class DailySalesInput {

   private Integer petrolPumpId;

   private List<DipInput> dipDetails;

    private List<FuelStockInput> stockDetails;

    private List<NozzleReadingInput> meterReading;

    private SalesInput sales;
}
