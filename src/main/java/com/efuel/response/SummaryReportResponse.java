package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.Getter;
import lombok.Setter;

import java.util.List;
import java.util.Map;

@Getter
@Setter
@JsonInclude(JsonInclude.Include.NON_NULL)
public class SummaryReportResponse {
    private Double openingBalance;
    private List<FuelSaleResponse> fuelSaleResponses;
    private  List<NonFuelSaleResponse> nonFuelSaleResponses;
    private Map<String, Double> creditPaymentReceived;
    private Double creditGiven;
    private Double advanceSalary;
    private Double expenses;
    private Double totalSale;
    private Double totalPayment;
    private Double closingBalance;
}
