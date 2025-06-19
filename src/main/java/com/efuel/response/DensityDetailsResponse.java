package com.efuel.response;

import java.util.List;

import lombok.Data;

@Data
public class DensityDetailsResponse {
	private Integer id;
	private String storeDate;
	private String fuelType;
	private String remark;
	private String image;
	private String base64Image;
	private Integer petrolPumpId;
	private Integer userId;

	private PreDecantationDensityCheckResponse preDecantation;
	private PostDecantationCheckResponse postDecantation;
	private ReceiptDetailsResponse receiptDetails;
	private List<TankerDetailsResponse> tankerDetails;
}
