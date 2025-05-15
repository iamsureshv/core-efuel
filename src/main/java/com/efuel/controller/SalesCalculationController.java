package com.efuel.controller;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;

import com.efuel.input.ClosingVolumeInput;
import com.efuel.input.DipInput;
import com.efuel.input.FuelStockInput;
import com.efuel.input.SalesCalculationInput;
import com.efuel.response.*;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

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

   @GetMapping("/getsalesexpense")
	public ResponseEntity<?> getExpenseDetails(@RequestParam Integer petrolPumpId) {
		SalesExpensesResponse summary = salesCalculationService.getExpenseSummary(petrolPumpId);
		return ResponseEntity.ok(summary);
	}

	@PostMapping("/addsalescalculation")
	public ResponseEntity<?> addSalesCalculation(
			@RequestParam Integer petrolPumpId,
			@RequestParam Integer userId,
			@RequestPart("SalesCalculationJson") String salesCalculationJson) {

		try {
			ObjectMapper objectMapper = new ObjectMapper();
			objectMapper.findAndRegisterModules();
			SalesCalculationInput salesCalculationInput = objectMapper.readValue(salesCalculationJson, SalesCalculationInput.class);

			if (salesCalculationInput == null || salesCalculationInput.getFuelSaleRequests() == null) {
				return ResponseEntity.badRequest().body(Collections.singletonMap("error", "Invalid request: Sales data is missing."));
			}

			String result = salesCalculationService.saveSalesCalculation(petrolPumpId, userId, salesCalculationInput);
			
			if (salesCalculationInput.getClosingVolumeInputs() != null && !salesCalculationInput.getClosingVolumeInputs().isEmpty()) {
				salesCalculationService.storeStockData(petrolPumpId, salesCalculationInput.getClosingVolumeInputs());
			}

			return ResponseEntity.ok(Collections.singletonMap("message", "Sales calculation and closing volume saved successfully"));

		} catch (JsonProcessingException e) {
			return ResponseEntity.status(HttpStatus.BAD_REQUEST)
					.body(Collections.singletonMap("error", "Invalid JSON format: " + e.getMessage()));
		} catch (IllegalArgumentException e) {
			return ResponseEntity.status(HttpStatus.BAD_REQUEST)
					.body(Collections.singletonMap("error", e.getMessage()));
		} catch (Exception e) {
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Collections.singletonMap("error", "Failed to save sales calculation: " + e.getMessage()));
		}
	}

	@GetMapping("/fuelsale")
	public ResponseEntity<SalesDispensingUnitResponse> getDispensingUnitDetails(@RequestParam Integer petrolPumpId,
																				@RequestParam(required = false) String dispensingUnit,
																				@RequestParam(required = false) String filter,
																				@RequestParam String date) {
		SalesDispensingUnitResponse response = salesCalculationService.getFuelSaleDetails(petrolPumpId, dispensingUnit,filter, date);
		return new ResponseEntity<>(response, HttpStatus.OK);
	}

	@GetMapping("/payment")
	public  ResponseEntity<List<SalesPaymentResponse>> getPaymentDetails(@RequestParam Integer petrolPumpId,
																   @RequestParam String date){
		List<SalesPaymentResponse> response =salesCalculationService.getPaymentDetails(petrolPumpId,date);
		return new ResponseEntity<>(response,HttpStatus.OK);
	}

	@GetMapping("/reportsummary")
	public ResponseEntity<SummaryReportResponse> getSummaryReport(@RequestParam Integer petrolPumpId,
																  @RequestParam String date){
		SummaryReportResponse response=salesCalculationService.getSummaryReport(petrolPumpId,date);
        return new ResponseEntity<>(response,HttpStatus.OK);
	}


}
