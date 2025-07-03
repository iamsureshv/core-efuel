package com.efuel.response;

import lombok.Data;

@Data
public class ReceiptDetailsResponse {
	private Double receiptQuantity;
	private String chamber1;
	private String chamber2;
	private String chamber3;
	private String chamber4;
	private String density15DegCelPerChalan;
}
