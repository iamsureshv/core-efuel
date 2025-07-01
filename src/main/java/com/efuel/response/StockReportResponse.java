package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class StockReportResponse {
    private  String fuelType;
    private  Double openingStock; //cuttentStock of given startDate
    private  Double receipt;        //total receipt of given date range
    private  Double total;          //openingStock + receipt
    private  Double saleStock;      // Sum of saleVolume from nozzle reading
}
