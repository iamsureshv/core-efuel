package com.efuel.input;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class CSOReportInput {
    private Integer petrolPumpId;
    private  String fromDate;
    private String toDate;
    private String serialNumber;
   private List<CSOReportDetailsInput> csoReportDetails;
}
