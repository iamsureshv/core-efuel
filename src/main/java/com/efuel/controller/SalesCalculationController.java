package com.efuel.controller;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.efuel.response.ProductCategoryDTO;
import com.efuel.response.SalesCalculationNozzleResponse;
import com.efuel.service.SaleCalculationService;
import com.efuel.serviceimpl.SalesCalculationServiceImpl;

import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/efuel/salesCalculation")
@RequiredArgsConstructor
public class SalesCalculationController {
	private final SaleCalculationService salesCalculationService;

	@GetMapping("/last-six-months/{petrolPumpId}")
	public ResponseEntity<Map<String, List<Map<String, String>>>> getLastSixMonthsSalesReport(
			@PathVariable Integer petrolPumpId) {
		Map<String, List<Map<String, String>>> report = salesCalculationService
				.getLastSixMonthsSalesReport(petrolPumpId);
		return ResponseEntity.ok(report);
	}

	@GetMapping("/dispensing-units")
	public ResponseEntity<?> getDispensingUnitsByPetrolPumpId(@RequestParam Integer petrolPumpId) {
		List<String> unitSerialNumbers = salesCalculationService.getAllThedespenseryUnit(petrolPumpId);

		Map<String, Object> response = new HashMap<>();

		if (unitSerialNumbers == null || unitSerialNumbers.isEmpty()) {
			response.put("status", HttpStatus.NOT_FOUND.value());
			response.put("message", "No dispensing units found for the given petrol pump ID");
			response.put("data", null);
			return new ResponseEntity<>(response, HttpStatus.NOT_FOUND);
		}

		response.put("status", HttpStatus.OK.value());
		response.put("message", "Dispensing unit serial numbers fetched successfully");
		response.put("data", unitSerialNumbers);
		return new ResponseEntity<>(response, HttpStatus.OK);
	}

	@GetMapping("/listOfNozzles")
	public ResponseEntity<?> listOfNozzles(@RequestParam Integer petrolpumpId, @RequestParam String dispensingUnit,
			@RequestParam String date) {

		List<SalesCalculationNozzleResponse> response = salesCalculationService
				.getAllNozzleDetailsOfADispensingUnit(dispensingUnit, petrolpumpId, date);

		Map<String, Object> responseBody = new LinkedHashMap<>();

		if (response.isEmpty()) {
			responseBody.put("status", HttpStatus.NOT_FOUND.value());
			responseBody.put("message", "No Nozzles Found for the given Dispensing Unit.");
			return new ResponseEntity<>(responseBody, HttpStatus.NOT_FOUND);
		}

		responseBody.put("status", HttpStatus.OK.value());
		responseBody.put("message", "Nozzle data fetched successfully");
		responseBody.put("data", response);
		return new ResponseEntity<>(responseBody, HttpStatus.OK);
	}

	@GetMapping("/non-fuel-sales/grouped-by-date")
	public ResponseEntity<?> getGroupedSalesByDate(@RequestParam String date) {
		List<ProductCategoryDTO> result = salesCalculationService.getGroupedNonFuelSalesByDate(date);

		if (result.isEmpty()) {
			return ResponseEntity.status(HttpStatus.NOT_FOUND)
					.body(Map.of("status", 404, "message", "No sales found for the given date."));
		}

		return ResponseEntity.ok(Map.of("status", 200, "message", "Data fetched successfully", "data", result));
	}

}
