package com.efuel.response;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class StockReportResponse {
    private  String fuelType;
    private  Double openingStock;
    private Double receipt;
    private  Double total;
    private  Double saleStock;
    private Double balance;
}
