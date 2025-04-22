package com.efuel.response;

import lombok.Data;

@Data
public class TankerDetailsResponse {
	private String tankName;
	private String observedDensity;
	private String observedTemp;
	private String densityAt15degCel;
}