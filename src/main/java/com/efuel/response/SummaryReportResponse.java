package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@JsonInclude(JsonInclude.Include.NON_NULL)
public class SummaryReportResponse {
    private Double openingBalance;
    private List<FuelSaleResponse> fuelSaleResponses;
    private  List<NonFuelSaleResponse> nonFuelSaleResponses;
    private Double creditPaymentReceived;
    private Double creditGiven;
    private Double Expenses;
    private Double AdvanceSalary;
    private Double total;
    private Double onlinePayment;
    private Double onlinePaymentWithoutTotal;
    private Double closingBalance;
}
