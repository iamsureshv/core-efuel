package com.efuel.response;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class DispensingUnitSalesDetailResponse {
    private String receiptCopy;
    private String receiptCopyFilePath;
    private String date;
    private String time;
    private String dispensingUnit;
    private List<DispensingUnitSaleResponse> dispensingUnitSales;

}
