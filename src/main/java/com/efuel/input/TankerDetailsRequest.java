package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class TankerDetailsRequest {
	private String tankName;
	private String observedDensity;
	private String observedTemp;
	private String densityAt15degCel;
}
