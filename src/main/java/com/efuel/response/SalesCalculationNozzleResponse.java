package com.efuel.response;

import lombok.*;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@ToString
public class SalesCalculationNozzleResponse {
	private String dispensingUnitId;
	private Integer NozzleId;
	private Integer nozzleNumber;
	private Double closingReading;
	private String fuelTypeType;
	private Double perLiterPrice;
}
