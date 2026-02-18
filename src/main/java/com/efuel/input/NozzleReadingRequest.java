package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class NozzleReadingRequest {

	private Integer nozzleId;
	private Double openingReading;
	private Double closingReading;
	private String date; // Expected in format: dd-MM-yyyy
	private Double saleAmount;
	private Double saleVolume;
	private String fuelType;
	private Integer nozzleNumber;
}
