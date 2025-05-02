package com.efuel.input;

import java.util.List;

import org.springframework.web.multipart.MultipartFile;

import lombok.Data;

@Data
public class FuelSaleRequest {
	private String dispensingUnit;
	private String date;
	private MultipartFile receiptCopy;
	private List<NozzleReadingRequest> nozzleReadings;
}
