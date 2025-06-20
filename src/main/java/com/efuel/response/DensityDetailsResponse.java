package com.efuel.response;

import java.util.List;

import lombok.Data;

@Data
public class DensityDetailsResponse {
	private Integer id;
	private Integer userId;
	private String remark;
	private String image;
	private String fuelType;
	private String storeDate;
	private Integer petrolPumpId;
	private String base64Image;

	private PreDecantationDensityCheckResponse preDecantation;
	private PostDecantationCheckResponse postDecantation;
	private ReceiptDetailsResponse receiptDetails;
	private List<TankerDetailsResponse> tankerDetails;
}
