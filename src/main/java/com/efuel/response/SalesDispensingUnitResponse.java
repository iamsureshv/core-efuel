package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@JsonInclude(JsonInclude.Include.NON_NULL)
public class SalesDispensingUnitResponse {
    private String dispensingUnitNo;
    private String receiptCopy;
    private String receiptCopyFilePath;
    private String date;
    private String time;
    private List<SaleDetailsResponse> sales;
    private List<ClosingVolumeResponse> closingVolumeResponses;
}
