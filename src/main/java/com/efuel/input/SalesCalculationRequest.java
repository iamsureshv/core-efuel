package com.efuel.input;

import lombok.Data;

@Data
public class SalesCalculationRequest {
	private String storedDate;
	private Integer managerId;
	private Integer petrolPumpId;
}
