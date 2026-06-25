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
	private List<NonFuelSaleResponse> nonFuelSaleResponses;
	private Double creditPaymentReceivedByCash;
	private Double creditPaymentReceivedByOtherModes;
	private Double creditGiven;
	private Double advanceSalary;
	private Double expenses;
	private Double totalSale;
	private Double totalPayment;
	private Double closingBalance;
}
