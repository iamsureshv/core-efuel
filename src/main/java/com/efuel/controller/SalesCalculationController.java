package com.efuel.controller;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.*;
import com.efuel.constants.EfuelConstants;
import com.efuel.input.SalesCalculationInput;
import com.efuel.response.*;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.efuel.service.SaleCalculationService;

import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/efuel/salesCalculation")
@RequiredArgsConstructor
public class SalesCalculationController {
	private final SaleCalculationService salesCalculationService;

	@GetMapping("/last-six-months")
	public ResponseEntity<Map<String, List<Map<String, Object>>>> getLastSixMonthsSalesReport(
			@RequestParam Integer petrolPumpId) {
		Map<String, List<Map<String, Object>>> report = salesCalculationService
				.getLastSixMonthsSalesReport(petrolPumpId);
		return ResponseEntity.ok(report);
	}

	@GetMapping("/dispensing-units")
	public ResponseEntity<?> getDispensingUnitsByPetrolPumpId(@RequestParam Integer petrolPumpId) {
		List<String> unitSerialNumbers = salesCalculationService.getAllThedespenseryUnit(petrolPumpId);

		Map<String, Object> response = new HashMap<>();

		if (unitSerialNumbers == null || unitSerialNumbers.isEmpty()) {
			response.put(EfuelConstants.STATUS, HttpStatus.NOT_FOUND.value());
			response.put(EfuelConstants.MESSAGE, "No dispensing units found for the given petrol pump ID");
			response.put("data", null);
			return new ResponseEntity<>(response, HttpStatus.NOT_FOUND);
		}

		response.put(EfuelConstants.STATUS, HttpStatus.OK.value());
		response.put(EfuelConstants.MESSAGE, "Dispensing unit serial numbers fetched successfully");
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
	public ResponseEntity<?> getExpenseDetails(@RequestParam Integer petrolPumpId, @RequestParam String date) {
		SalesExpensesResponse summary = salesCalculationService.getExpenseSummary(petrolPumpId, date);
		return ResponseEntity.ok(summary);
	}

	@PostMapping("/addsalescalculation")
	public ResponseEntity<?> addSalesCalculation(@RequestParam Integer petrolPumpId, @RequestParam Integer userId,
			@RequestPart("SalesCalculationJson") String salesCalculationJson) {
		try {
			ObjectMapper objectMapper = new ObjectMapper();
			objectMapper.findAndRegisterModules();
			SalesCalculationInput salesCalculationInput = objectMapper.readValue(salesCalculationJson,
					SalesCalculationInput.class);

//			System.err.println("Received Sales Calculation Input: " + salesCalculationInput);

			if (salesCalculationInput == null || salesCalculationInput.getFuelSaleRequests() == null) {
				return ResponseEntity.badRequest()
						.body(Collections.singletonMap("error", "Invalid request: Sales data is missing."));
			}
			String result = salesCalculationService.saveSalesCalculation(petrolPumpId, userId, salesCalculationInput);
			if (salesCalculationInput.getClosingVolumeInputs() != null
					&& !salesCalculationInput.getClosingVolumeInputs().isEmpty()) {
				salesCalculationService.storeStockData(petrolPumpId, salesCalculationInput.getClosingVolumeInputs(),
						salesCalculationInput.getFuelSaleRequests().get(0).getDate() + " "
								+ salesCalculationInput.getFuelSaleRequests().get(0).getTime().substring(0, 5));
			}

			return ResponseEntity
					.ok(Collections.singletonMap("message", "Sales calculation and closing volume saved successfully"));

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
	public ResponseEntity<?> getDispensingUnitDetails(@RequestParam Integer petrolPumpId, @RequestParam String date) {
		try {
			SalesDispensingUnitResponse response = salesCalculationService.getFuelSaleDetails(petrolPumpId, date);

			if (response != null) {
				Map<String, Object> successResponse = new HashMap<>();
				successResponse.put("status", "success");
				successResponse.put("data", response);
				return ResponseEntity.ok(successResponse);
			}
			return ResponseEntity.status(HttpStatus.NOT_FOUND)
					.body(Collections.singletonMap("error", "Fuel sale details not found for the given criteria."));

		} catch (RuntimeException e) {
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Collections.singletonMap("error", "Failed to fetch fuel sale details: " + e.getMessage()));
		}
	}

	@GetMapping("/payment")
	public ResponseEntity<?> getPaymentDetails(@RequestParam Integer petrolPumpId, @RequestParam String date) {
		try {
			if (petrolPumpId == null || petrolPumpId <= 0) {
				return ResponseEntity.badRequest().body(Collections.singletonMap("error", "Invalid Petrol Pump ID"));
			}

			DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
			DateTimeFormatter dbFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

			LocalDate parsedDate;
			try {
				parsedDate = LocalDate.parse(date, inputFormatter);
			} catch (DateTimeParseException e) {
				return ResponseEntity.badRequest()
						.body(Collections.singletonMap("error", "Invalid date format. Use dd/MM/yyyy."));
			}

			String formattedDate = parsedDate.format(dbFormatter);

			List<SalesPaymentResponse> response = salesCalculationService.getPaymentDetails(petrolPumpId,
					formattedDate);

			if (response == null || response.isEmpty()) {
				return ResponseEntity.status(HttpStatus.NOT_FOUND)
						.body(Collections.singletonMap("error", "Payment details not found for Petrol Pump ID: "
								+ petrolPumpId + " on date: " + formattedDate));
			}

			return ResponseEntity.ok(response);
		} catch (RuntimeException e) {
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Collections.singletonMap("error", "Failed to fetch payment details: " + e.getMessage()));
		}
	}

	@GetMapping("/reportsummary")
	public ResponseEntity<?> getSummaryReport(@RequestParam Integer petrolPumpId, @RequestParam String date) {

		try {
			if (petrolPumpId == null || petrolPumpId <= 0) {
				return ResponseEntity.badRequest().body(Collections.singletonMap("error", "Invalid Petrol Pump ID"));
			}

			DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
			DateTimeFormatter dbFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

			LocalDate parsedDate = null;
			try {
				parsedDate = LocalDate.parse(date, inputFormatter);
			} catch (DateTimeParseException e) {
				return ResponseEntity.badRequest()
						.body(Collections.singletonMap("error", "Invalid date format. Use dd/MM/yyyy."));
			}

			String formattedDate = parsedDate.format(dbFormatter);

			SummaryReportResponse response = salesCalculationService.getSummaryReport(petrolPumpId, formattedDate);

			if (response == null) {
				return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error",
						"No summary report found for Petrol Pump ID: " + petrolPumpId + " on date: " + formattedDate));
			}

			Map<String, Object> successResponse = new HashMap<>();
			successResponse.put("status", "success");
			successResponse.put("data", response);
			return ResponseEntity.ok(successResponse);

		} catch (Exception e) {
			e.printStackTrace();
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Collections.singletonMap("error", "Failed to fetch summary report: " + e.getMessage()));
		}
	}

	@PutMapping("/editsalescalculation")
	public ResponseEntity<?> editSalesCalculation(@RequestParam Integer petrolPumpId, @RequestParam Integer userId,
			@RequestParam Integer salesCalculationId,
			@RequestPart("SalesCalculationJson") String salesCalculationJson) {

		try {
			ObjectMapper objectMapper = new ObjectMapper();
			objectMapper.findAndRegisterModules();
			SalesCalculationInput salesCalculationInput = objectMapper.readValue(salesCalculationJson,
					SalesCalculationInput.class);

			if (salesCalculationInput == null || salesCalculationInput.getFuelSaleRequests() == null) {
				return ResponseEntity.badRequest()
						.body(Collections.singletonMap("error", "Invalid request: Sales data is missing."));
			}

			String result = salesCalculationService.editSalesCalculation(petrolPumpId, userId, salesCalculationId,
					salesCalculationInput);

			if (salesCalculationInput.getClosingVolumeInputs() != null
					&& !salesCalculationInput.getClosingVolumeInputs().isEmpty()) {
				salesCalculationService.editStockData(petrolPumpId, salesCalculationInput.getClosingVolumeInputs(),
						salesCalculationInput.getFuelSaleRequests().get(0).getDate().replace('/', '-') + " "
								+ salesCalculationInput.getFuelSaleRequests().get(0).getTime().substring(0, 5));
			}

			return ResponseEntity.ok(
					Collections.singletonMap("message", "Sales calculation and closing volume updated successfully"));

		} catch (JsonProcessingException e) {
			return ResponseEntity.status(HttpStatus.BAD_REQUEST)
					.body(Collections.singletonMap("error", "Invalid JSON format: " + e.getMessage()));
		} catch (IllegalArgumentException e) {
			return ResponseEntity.status(HttpStatus.BAD_REQUEST)
					.body(Collections.singletonMap("error", e.getMessage()));
		} catch (Exception e) {
			e.printStackTrace();
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Collections.singletonMap("error", "Failed to save sales calculation: " + e.getMessage()));
		}
	}

	@DeleteMapping("/deleteSalesCalculation")
	public ResponseEntity<String> deleteSalesCalculation(@RequestParam Integer petrolPumpId,
			@RequestParam Integer salesCalculationId, @RequestParam String date) {
		DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
		String formattedDate = LocalDate.parse(date, inputFormatter).format(inputFormatter);

		salesCalculationService.deleteSalesCalculation(petrolPumpId, salesCalculationId, formattedDate);
		return ResponseEntity.ok("Sales calculation deleted successfully.");
	}

	@PostMapping("/approvesalescalculation")
	public ResponseEntity<Map<String, String>> approveSalesCalculation(@RequestParam Integer salesCalculationId,
			@RequestParam Integer petrolPumpId, @RequestParam Boolean isApproved,
			@RequestParam(required = false) String remarks, @RequestParam Integer approvedById) {

		Map<String, String> response = new HashMap<>();

		if (!isApproved && (remarks == null || remarks.trim().isEmpty())) {
			response.put("error", "Remarks are mandatory when rejecting the sales calculation.");
			return ResponseEntity.badRequest().body(response);
		}

		salesCalculationService.approveSalesCalcualtion(salesCalculationId, petrolPumpId, isApproved, remarks,
				approvedById);

		if (isApproved) {
			response.put("message", "Sales calculation successfully approved by Admin.");
		} else {
			response.put("message", "Sales calculation rejected by Admin with remarks.");
		}

		return ResponseEntity.ok(response);
	}

	@GetMapping("/listofsalescalculation")
	public ResponseEntity<?> getListOfSalesCalculation(@RequestParam Integer petrolPumpId) {
		List<SalesCalculationResponse> responseList = salesCalculationService
				.getSalesCalculationsByPetrolPumpId(petrolPumpId);
		return ResponseEntity.ok(responseList);
	}

	@GetMapping("/getTankAndFuelType")
	public ResponseEntity<?> getAllTankAndFuelType(@RequestParam Integer petrolPumpId,
			@RequestParam(required = false) String fuelType) {
		try {
			Map<String, Object> response = salesCalculationService.getAllFuelTypeAndTank(petrolPumpId, fuelType);
			return ResponseEntity.ok(response);
		} catch (RuntimeException e) {
			if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)) {
				return ResponseEntity.status(HttpStatus.BAD_REQUEST)
						.body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			} else {
				return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
						.body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			}
		}
	}

	@GetMapping("/getfueltypeandtanknumber")
	public ResponseEntity<?> getFuelTypeTankNumberForPetrolPumpId(@RequestParam Integer petrolPumpId) {
		List<FuelTypeGroupedResponse> fuelTypeAndTankNumberResponses = salesCalculationService
				.getFuelTyoeAndTankNumbersByPetrolPumpId(petrolPumpId);
		return ResponseEntity.ok(fuelTypeAndTankNumberResponses);
	}

}
