package com.efuel.response;

import lombok.Data;

@Data
public class PreDecantationDensityCheckResponse {
	private String observedDensity;
	private String observedTempreture;
	private String densityAt15DegCel;
}
