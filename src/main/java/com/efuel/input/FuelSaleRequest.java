package com.efuel.input;

import java.util.List;

import lombok.RequiredArgsConstructor;
import org.springframework.web.multipart.MultipartFile;

import lombok.Data;

@Data
@RequiredArgsConstructor
public class FuelSaleRequest {
	private String dispensingUnit;
	private String date;
	private String time;
	private MultipartFile receiptCopy;
	private List<NozzleReadingRequest> nozzleReadings;
}
