package com.efuel.controller;

import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.DensityExcelExporter;
import com.efuel.input.DensityDetailsFullRequest;
import com.efuel.response.DensityDetailsResponse;
import com.efuel.service.DensityService;
import com.efuel.service.TankService;
import com.fasterxml.jackson.databind.ObjectMapper;

import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;

@RequiredArgsConstructor
@RestController
@RequestMapping("efuel/densityDetails")
public class DensityDetailsController {
	private final DensityService densityService;
	private final DensityExcelExporter densityExcelExporter;
	private final TankService tankService;

	@PostMapping("/register")
	public ResponseEntity<?> registerDensityDetails(@RequestPart("data") String data,
			@RequestPart("multipartFile") List<MultipartFile>multipartFiles) {
		try {
			ObjectMapper objectMapper = new ObjectMapper();
			// Expecting a JSON array string
			List<DensityDetailsFullRequest> requests = Arrays.asList(
					objectMapper.readValue(data, DensityDetailsFullRequest[].class));

			Map<String, Object> message = densityService.saveDensityDetails(requests, multipartFiles);
			return ResponseEntity.ok(message);
		} catch (Exception e) {
			e.printStackTrace();
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Map.of(EfuelConstants.MESSAGE, "Error: " + e.getMessage()));
		}
	}

	@PostMapping("/update")
	public ResponseEntity<Map<String, Object>> updateDensityDetails(@RequestPart("data") String request,
			@RequestPart(value = "multipartFile", required = false) MultipartFile file) {

		try {
			// Convert JSON string to Java object
			ObjectMapper objectMapper = new ObjectMapper();
			DensityDetailsFullRequest densityRequest = objectMapper.readValue(request, DensityDetailsFullRequest.class);

			// Call service with deserialized object
			Map<String, Object> response = densityService.updateDensityDetails(densityRequest, file);
			return ResponseEntity.ok(response);

		} catch (Exception e) {
			return ResponseEntity.badRequest().body(Map.of("message", "Invalid request: " + e.getMessage()));
		}
	}

	@GetMapping("/getAllDatesForSubmittedOrnot")
	public ResponseEntity<?> getAllDatesForSubmittedOrnot(@RequestParam Integer petrolPumpId) {
		return ResponseEntity.ok(densityService.getLastSixMonthsReport(petrolPumpId));
	}

	@GetMapping("/density-details")
	public ResponseEntity<?> getByDateAndFuelType(@RequestParam String date, @RequestParam String fuelType) {
		DensityDetailsResponse result = densityService.getDensityDetailsByDateAndFuelType(date, fuelType);

		Map<String, Object> response = new HashMap<>();

		if (result == null) {
			response.put("status", HttpStatus.NOT_FOUND.value());
			response.put("message", "No density details found for the given date and fuel type");
			response.put("data", null);
			return new ResponseEntity<>(response, HttpStatus.NOT_FOUND);
		}

		response.put("status", HttpStatus.OK.value());
		response.put("message", "Density details fetched successfully");
		response.put("data", result);
		return new ResponseEntity<>(response, HttpStatus.OK);
	}

	@GetMapping("/export-density-details")
	public ResponseEntity<?> exportDensityDetails(HttpServletResponse response, @RequestParam String startDate,
			@RequestParam String endDate, @RequestParam Integer petrolPumpId) throws java.io.IOException {
		List<DensityDetailsResponse> data = densityService.getDensityDetailsBetweenDates(startDate, endDate,
				petrolPumpId); // Your service method
		System.err.println(data);
		return exportDensityData(data, response);
	}

	public ResponseEntity<?> exportDensityData(List<DensityDetailsResponse> dataList, HttpServletResponse response)
			throws java.io.IOException {

		if (dataList == null || dataList.isEmpty()) {
			return ResponseEntity.status(HttpStatus.BAD_REQUEST)
					.body(Map.of("status", HttpStatus.BAD_REQUEST.value(), "message", "No data available to export"));
		}

		// This will write to response directly and return true/false if needed
		boolean exported = densityExcelExporter.exportToExcel(dataList, response);

		if (exported) {
			return ResponseEntity.ok().build(); // File already written to response
		} else {
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Map.of("status", 500, "message", "Failed to export Excel"));
		}
	}

	@GetMapping("/by-fuel-type")
	public ResponseEntity<Map<String, Object>> getAllTankByFuelType(@RequestParam Integer petrolPumpId,
			@RequestParam String fuelType) {
		Map<String, Object> response = tankService.getAllTankByFuelType(petrolPumpId, fuelType);
		return ResponseEntity.ok(response);
	}
}
