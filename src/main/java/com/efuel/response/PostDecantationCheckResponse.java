package com.efuel.response;

import lombok.Data;

@Data
public class PostDecantationCheckResponse {
	private String observedDensity;
	private String observedTempreture;
	private String densityAt15DegCel;
}
