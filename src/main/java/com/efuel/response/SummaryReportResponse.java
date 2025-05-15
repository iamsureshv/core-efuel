package com.efuel.response;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class SummaryReportResponse {
    private Double openingBalance;
    private List<FuelSaleResponse> fuelSaleResponses;
    private  List<NonFuelSaleResponse> nonFuelSaleResponses;
    private Double creditPaymentReceived;
    private Double creditGivenAndExpenses;
    private Double Expenses;
    private Double total;
    private Double onlinePayment;
    private Double onlinePaymentWithoutTotal;

}
