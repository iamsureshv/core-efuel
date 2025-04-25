package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class DensityDetailsRequest {
	private Integer id;
	private Integer userId;
	private String date;
	private String fuelType;
	private String remark;
	private Integer petrolpumpId;
}
