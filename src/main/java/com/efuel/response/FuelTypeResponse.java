package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class FuelTypeResponse {
    private String group;

    private List<DipData> dipLists;
    private List<StockData> stockList;
    private List<MeterData> meterList;
    private List<SalesData> salesList;
}
