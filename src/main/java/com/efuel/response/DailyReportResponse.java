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
public class DailyReportResponse {
    private Integer id;
    private String dailySalesReport;
    private String saleDate;
    private String createdBy;
    private List<FuelTypeResponse> fuelTypes;
}
