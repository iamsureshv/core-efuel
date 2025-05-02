package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class SalesCalculationNozzleResponse {
	private String dispensingUnitId;
	private Integer NozzleId;
	private Integer nozzleNumber;
	private Double closingReading;
	private String fuelTypeType;
	private String perLiterPrice;
}
